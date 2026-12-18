# AI Service Integration

## Where the AI Call Runs

Call the AI provider from your server, not from the browser:

- A provider key in client code is visible to every user. Build-time variables such as `import.meta.env.VITE_*` are inlined into the client bundle, so they count as client code.
- Azure OpenAI credentials must stay on the server. Do not call Azure OpenAI from client code.
- Google Dialogflow needs a server too: Google's CORS policy blocks the requests it needs from the browser.

The Chat calls an endpoint your application owns, such as `/api/chat`, and that endpoint calls the provider. Call a provider from the browser only for a local prototype, and only when the user asks for one; see [Prototype Only: Calling the Provider from the Browser](#prototype-only-calling-the-provider-from-the-browser).

AI output is untrusted, like user input: a model can be made to produce malicious HTML, for example through prompt injection. Chat shows message `text` as plain text, so this matters when a `messageTemplate` renders it as HTML. See [markdown.md](markdown.md).

---

## Your AI Endpoint

Implement it in any backend stack. The endpoint:

1. Identifies the user from the session or token, not from fields the client sends, and applies your authorization and rate limits.
2. Keeps the provider key in server configuration or a secret store.
3. Builds the provider request on the server: the model, the system prompt, and the conversation the client sent. The client does not choose the key, the provider URL, or the model.
4. Forwards the request to the provider (OpenAI, Azure OpenAI, Dialogflow, or another service).
5. Returns the reply: JSON `{ "text": "..." }` for a one-shot reply, or a chunked `text/plain` body that contains only the generated text for a streamed reply.
6. On failure, returns a non-2xx status with a generic message, without provider details or secrets.

Provider SDK calls, model names, and API versions change between releases, so take them from the provider's current documentation. The DevExtreme guide [Chat: Integrate with AI Service](https://js.devexpress.com/Documentation/Guide/UI_Components/Chat/Integrate_with_AI_Service/) includes an ASP.NET Web API sample for Azure OpenAI and a Node.js sample for Dialogflow.

The client samples below call `/api/chat` (one-shot) and `/api/chat/stream` (streaming) with this request body:

```json
{ "messages": [{ "role": "user", "content": "Hello!" }, { "role": "assistant", "content": "Hi! How can I help?" }] }
```

---

## General Pattern

1. The user submits a message, and `onMessageEntered` fires.
2. Set `typingUsers` to show the typing indicator.
3. Send the conversation to your endpoint (one-shot or streaming).
4. Render the reply and clear `typingUsers`.
5. Handle errors with `alerts` and `disabled`.

> For Markdown in AI responses, see [markdown.md](markdown.md).

---

## Client Helpers (framework-agnostic)

```ts
// TypeScript: these call your application's endpoint, not the AI provider
type ChatTurn = { role: 'user' | 'assistant'; content: string };

// Turns Chat messages into the conversation the endpoint expects
function toConversation(
    messages: { author?: { id?: string | number }; text?: string }[],
    assistantId: string | number
): ChatTurn[] {
    return messages.map(m => ({
        role: m.author?.id === assistantId ? 'assistant' : 'user',
        content: m.text ?? ''
    }));
}

async function fetchAIResponse(conversation: ChatTurn[]): Promise<string> {
    const response = await fetch('/api/chat', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ messages: conversation })
    });
    if (!response.ok) throw new Error(`AI error: ${response.status}`);
    const data: { text: string } = await response.json();
    return data.text;
}

async function streamAIResponse(conversation: ChatTurn[], onChunk: (text: string) => void): Promise<void> {
    const response = await fetch('/api/chat/stream', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ messages: conversation })
    });
    if (!response.ok || !response.body) throw new Error(`AI error: ${response.status}`);
    const reader = response.body.getReader();
    const decoder = new TextDecoder();
    for (;;) {
        const { done, value } = await reader.read();
        if (done) break;
        // '' when the chunk holds only part of a multi-byte character: skip it, so no empty reply is shown
        const text = decoder.decode(value, { stream: true });
        if (text) onChunk(text);
    }
    const tail = decoder.decode(); // bytes of a character split across the last chunks
    if (tail) onChunk(tail);
}
```

> The `/api/chat` and `/api/chat/stream` routes and the `{ messages }` / `{ text }` shapes are examples. Use the contract your endpoint defines.

---

## React — One-Shot Integration

```tsx
import { useCallback, useRef, useState } from 'react';
import { Chat, type ChatTypes } from 'devextreme-react/chat';

const currentUser: ChatTypes.User = { id: '1', name: 'You' };
const assistant:   ChatTypes.User = { id: '2', name: 'Assistant' };

function App() {
    const [messages,     setMessages]     = useState<ChatTypes.Message[]>([]);
    const [typingUsers,  setTypingUsers]  = useState<ChatTypes.User[]>([]);
    const [alerts,       setAlerts]       = useState<ChatTypes.Alert[]>([]);
    const [isDisabled,   setIsDisabled]   = useState(false);
    // The conversation sent to the endpoint. A ref, so a reply that arrives while
    // the user sends the next message is not lost to a stale `messages` value.
    const history = useRef<ChatTypes.Message[]>([]);

    const onMessageEntered = useCallback(async (e: ChatTypes.MessageEnteredEvent) => {
        history.current = [...history.current, e.message];
        setMessages(prev => [...prev, e.message]);
        setTypingUsers([assistant]);

        try {
            const text = await fetchAIResponse(toConversation(history.current, assistant.id!));
            const reply: ChatTypes.Message = { author: assistant, timestamp: Date.now(), text };
            history.current = [...history.current, reply];
            setMessages(prev => [...prev, reply]);
        } catch {
            setAlerts([{ id: Date.now(), message: 'AI service unavailable. Please try again.' }]);
            setIsDisabled(true);
        } finally {
            setTypingUsers([]);
        }
    }, []);

    return (
        <Chat
            user={currentUser}
            items={messages}
            typingUsers={typingUsers}
            alerts={alerts}
            disabled={isDisabled}
            onMessageEntered={onMessageEntered}
            height={500}
        />
    );
}
```

> In a real application, take `currentUser` from your authentication context instead of a constant. See **Multi-User Setup** in SKILL.md.

---

## Streaming Responses

Your endpoint streams the generated text, and the client reads the response body chunk by chunk:

1. Show the typing indicator until the first chunk arrives.
2. On the first chunk, add the reply message with an `id`.
3. Append each later chunk to that message's `text`: replace the message (React, Vue) or push an update to the store (`dataSource`), so the component re-renders.
4. Add the reply to the conversation only if text arrived, so a failed stream leaves no empty assistant turn.

### React — Streaming

This uses the `history` ref from the one-shot sample above.

```tsx
const onMessageEntered = useCallback(async (e: ChatTypes.MessageEnteredEvent) => {
    history.current = [...history.current, e.message];
    setMessages(prev => [...prev, e.message]);
    setTypingUsers([assistant]);

    const reply: ChatTypes.Message = { id: crypto.randomUUID(), author: assistant, timestamp: Date.now(), text: '' };
    let started = false;

    try {
        await streamAIResponse(toConversation(history.current, assistant.id!), chunk => {
            reply.text += chunk;
            const snapshot = { ...reply };
            if (!started) {
                started = true;
                setTypingUsers([]);
                setMessages(prev => [...prev, snapshot]);
            } else {
                setMessages(prev => prev.map(m => (m.id === reply.id ? snapshot : m)));
            }
        });
    } catch {
        setAlerts([{ id: Date.now(), message: 'AI service unavailable. Please try again.' }]);
    } finally {
        setTypingUsers([]);
        if (reply.text) history.current = [...history.current, { ...reply }];
    }
}, []);
```

### Angular — Streaming

This keeps the messages in signals bound to `[items]` (see [messages.md](messages.md), Rendering a Sent Message — Angular) and reuses `toConversation()` and `streamAIResponse()` from Client Helpers. A store-backed chat updates the reply with `store.push([{ type: 'update', key: reply.id, data: { text: reply.text } }])` instead.

```ts
// The state is in signals: zoneless and OnPush components do not re-render plain fields.
messages = signal<DxChatTypes.Message[]>([]);
typingUsers = signal<DxChatTypes.User[]>([]);
alerts = signal<DxChatTypes.Alert[]>([]);
private history: DxChatTypes.Message[] = [];

async onMessageEntered(e: DxChatTypes.MessageEnteredEvent) {
    this.messages.update(list => [...list, e.message]);
    this.history = [...this.history, e.message];
    this.typingUsers.set([this.assistant]);

    const reply: DxChatTypes.Message = { id: crypto.randomUUID(), author: this.assistant, timestamp: Date.now(), text: '' };

    try {
        let started = false;
        await streamAIResponse(toConversation(this.history, this.assistant.id!), chunk => {
            reply.text += chunk;
            const snapshot = { ...reply };
            if (!started) {
                started = true;
                this.typingUsers.set([]);
                this.messages.update(list => [...list, snapshot]);
            } else {
                this.messages.update(list => list.map(m => (m.id === reply.id ? snapshot : m)));
            }
        });
    } catch {
        this.alerts.set([{ id: Date.now(), message: 'AI service unavailable. Please try again.' }]);
    } finally {
        this.typingUsers.set([]);
        // Keep the conversation in step with the screen: a partial reply stays, an empty one is dropped.
        if (reply.text) this.history = [...this.history, { ...reply }];
    }
}
```

```html
<dx-chat
    [user]="currentUser"
    [items]="messages()"
    [typingUsers]="typingUsers()"
    [alerts]="alerts()"
    (onMessageEntered)="onMessageEntered($event)">
</dx-chat>
```

---

## Tool Call Visualization (26.2+)

Chat can show the tools (functions) an AI model called to produce a response. Calls appear at the top of the message bubble, above the response text. Each call is a collapsible item with its arguments and result; a message with several calls also shows the total count.

Chat only **displays** tool calls. It does not run tools or talk to the model: the app runs the tool loop and puts the collected calls into the `toolCalls` array of the assistant's **text message**.

Each `ToolCall` has `name` (the title), `arguments`, `result` (string or object), `status` (`'success'` by default, or `'error'`, which shows an error badge), and `expanded` (initially open; overrides `toolCallOptions.expandAll` for this call).

`toolCallOptions` has `expandAll` and `showInMessageTemplate`. A custom `messageTemplate` hides tool calls unless `showInMessageTemplate` is `true` (see [templates.md](templates.md)).

The loop is the same in every framework. Only the code that inserts the message and sets `toolCallOptions` differs.

### Tool loop (framework-agnostic TypeScript)

```ts
import type { OpenAI } from 'openai';
import type { ToolCall } from 'devextreme/ui/chat';
// Or use the framework alias: ChatTypes.ToolCall (React), DxChatTypes.ToolCall (Angular, Vue)

type AIMessage = OpenAI.ChatCompletionMessageParam;
type FunctionCall = { id: string; function: { name: string; arguments: string } };

const MAX_TOOL_ROUNDS = 3;

// Allowlist: the model can only run tools registered here
const toolImplementations: Record<string, (args: any) => string | object | Promise<string | object>> = {
    getWeather: ({ city }) => {
        const weather: Record<string, string> = { london: '15°C', barcelona: '21°C' };
        const value = weather[String(city).toLowerCase()];
        if (!value) throw new Error('Failed to execute the tool');
        return value;
    }
};

async function runTool(call: FunctionCall): Promise<ToolCall> {
    const { name } = call.function;
    let args: Record<string, unknown> = {};

    try {
        args = JSON.parse(call.function.arguments || '{}');
    } catch {
        return { name, arguments: {}, status: 'error', result: 'Invalid tool arguments' };
    }

    try {
        // Own properties only: names such as `toString` or `constructor` must not resolve to inherited functions
        const implementation = Object.prototype.hasOwnProperty.call(toolImplementations, name)
            ? toolImplementations[name]
            : undefined;
        if (!implementation) throw new Error(`Unknown tool: ${name}`);

        const value = await implementation(args);
        const result = typeof value === 'string' ? value : JSON.stringify(value, null, 2);
        return { name, arguments: args, status: 'success', result };
    } catch (err) {
        return { name, arguments: args, status: 'error', result: err instanceof Error ? err.message : 'Tool failed' };
    }
}

// `requestModel` posts messageList and the tool definitions to your endpoint, not to the provider,
// and returns the model message ({ content, tool_calls }). See the endpoint contract in Notes below.
async function getAIResponse(
    messageList: AIMessage[],
    toolCalls: ToolCall[] = [],
    round = 0
): Promise<{ text: string; toolCalls: ToolCall[] }> {
    const answer = await requestModel(messageList);
    const calls = (answer.tool_calls ?? []).filter(({ type }) => type === 'function') as FunctionCall[];

    if (!calls.length) {
        return { text: answer.content ?? '', toolCalls };
    }
    if (round === MAX_TOOL_ROUNDS) {
        throw new Error('The model requested too many tool calls. Try rephrasing your request.');
    }

    messageList.push({ role: 'assistant', content: answer.content, tool_calls: calls as any });

    const results = await Promise.all(calls.map(runTool));
    results.forEach((result, index) => {
        messageList.push({
            role: 'tool',
            tool_call_id: calls[index].id,
            content: result.status === 'error' ? `Error: ${result.result}` : String(result.result)
        });
    });

    return getAIResponse(messageList, [...toolCalls, ...results], round + 1);
}
```

Call `getAIResponse` from your `onMessageEntered` handler: set `typingUsers`, catch errors into `alerts`, and on error restore the conversation history to its previous length, as the jQuery wiring below does. Then insert the assistant message:

```ts
const message = {
    id: Date.now(),
    timestamp: new Date(),
    author: assistant,
    text,
    ...(toolCalls.length ? { toolCalls } : {})
};
```

### Wiring

Insert the assistant message like any other message (`dataSource.store().push(...)`, or a new `items` array; in Angular, write the array to a `signal`). Set `toolCallOptions` through the framework's usual nested-option syntax (a child element in React, Angular (`<dxo-chat-tool-call-options>`), and Vue; `.ToolCallOptions(...)` in ASP.NET Core). In ASP.NET Core the tool loop runs in client-side JavaScript as in the example below.

```html
<div id="chat"></div>
```

```js
const messages = [];

const dataSource = new DevExpress.data.DataSource({
    store: new DevExpress.data.CustomStore({
        key: 'id',
        load: () => Promise.resolve([...messages]),
        // Chat calls insert() for the user's message; insertMessage() below records and shows it
        insert: (message) => Promise.resolve(message)
    }),
    paginate: false
});

// The only place that records a message and updates the UI
function insertMessage(data) {
    const message = { id: crypto.randomUUID(), ...data };
    messages.push(message);
    dataSource.store().push([{ type: 'insert', data: message }]);
}

// The conversation sent to your endpoint (not the Chat messages); the endpoint adds the system prompt
const history = [];

const chat = $('#chat').dxChat({
    user: currentUser,
    dataSource,
    reloadOnChange: false,
    toolCallOptions: { expandAll: false },
    onMessageEntered: async ({ message }) => {
        insertMessage(message);

        const historyLength = history.length;
        history.push({ role: 'user', content: message.text });
        chat.option('typingUsers', [assistant]);

        try {
            const { text, toolCalls } = await getAIResponse(history);
            history.push({ role: 'assistant', content: text });
            insertMessage({
                author: assistant,
                timestamp: Date.now(),
                text,
                ...(toolCalls.length ? { toolCalls } : {})
            });
        } catch (err) {
            history.length = historyLength;
            chat.option('alerts', [{ message: err.message }]);
        } finally {
            chat.option('typingUsers', []);
        }
    }
}).dxChat('instance');
```

### Notes

- Set `toolCalls` only on the final assistant message, and only when at least one tool ran.
- Do not add `toolCalls` to the conversation history you send to the model. The history carries the same information as `role: 'assistant'` (`tool_calls`) and `role: 'tool'` messages.
- The tools above are declared locally. Tools exposed by an MCP server work the same way: map each model request to the server call, then report its name, arguments, status, and result as a `ToolCall`.
- `requestModel` sends the conversation and the tool definitions to your endpoint, which calls the provider with the key and the system prompt (see [Your AI Endpoint](#your-ai-endpoint)) and returns the model message. This endpoint needs a different contract than `/api/chat`: the request is `{ messages, tools }`, where `messages` also contains `assistant` messages with `tool_calls` and `tool` messages, and the response is the provider's assistant message (`content` and `tool_calls`), not `{ text }`. You can also run the whole loop on the server and return `{ text, toolCalls }`.
- Treat tool arguments as untrusted model output: run only registered tools and validate arguments before using them. Render `result` as text, never as HTML.

---

## Popup Embedding

A common pattern for AI chatbots is a floating button that opens a Chat in a popup at the bottom-right corner.

```js
// jQuery
const assistant = { id: '2', name: 'Assistant' };

$('#action').dxSpeedDialAction({
    label: 'Chat',
    icon: 'send',
    onClick() { popup.show(); }
});

const popup = $('#popup').dxPopup({
    position: 'right bottom',
    width: 400,
    height: 650,
    shading: false,
    dragEnabled: false,
    contentTemplate(contentElement) {
        $('<div>').attr('id', 'chat').dxChat({
            width: 400,
            height: 600,
            user: currentUser,
            items: [{ author: assistant, timestamp: Date.now(), text: 'Hello! How can I help?' }],
            onMessageEntered({ component, message }) {
                component.renderMessage(message);
                // call your AI endpoint here...
            }
        }).appendTo(contentElement);
    }
}).dxPopup('instance');
```

```css
/* Remove inner padding so Chat fills the popup */
#chat { border: none; }
.dx-popup-content-scrollable { padding: 0; overflow: hidden; }
```

For Angular/Vue/React, nest `<dx-chat>` / `<DxChat>` / `<Chat>` inside `<dx-popup>` / `<DxPopup>` / `<Popup>` and control visibility with a bound `visible` property.

---

## Prototype Only: Calling the Provider from the Browser

Use this only for a local prototype that the user asks for, with their own key, and never deploy it: the key ships to every browser that loads the page. Do not use it for Azure OpenAI or Dialogflow, even in a prototype: keep their credentials on a server (see [Where the AI Call Runs](#where-the-ai-call-runs)).

The OpenAI SDK refuses to run in a browser unless you pass `dangerouslyAllowBrowser: true`. Check the provider's documentation for the current SDK call and model name:

```ts
// Prototype only: exposes the API key to anyone who opens the page
import OpenAI from 'openai';

const openai = new OpenAI({ apiKey: import.meta.env.VITE_OPENAI_API_KEY, dangerouslyAllowBrowser: true });
```

To move the prototype to production, put the provider call in [Your AI Endpoint](#your-ai-endpoint) and switch the client to the helpers above.
