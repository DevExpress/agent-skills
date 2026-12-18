# Markdown Support

## Overview

Chat shows a message's `text` as plain text. To render Markdown (from users or AI responses), convert it to HTML inside `messageTemplate` (React: `messageRender`) with a third-party library, so every message is processed on render.

**Recommended libraries:**

| Library | Use case |
|---|---|
| `micromark` | Lightweight; CommonMark only |
| `unified` + `remark` + `rehype` | Full-featured; supports extensions (GFM, syntax highlighting) |

## Safety

Message text from users and from AI models is untrusted. A model can be made to produce malicious HTML, for example through prompt injection, so treat AI output like user input:

- Keep the converter's safe defaults. micromark shows raw HTML as text and drops links with dangerous protocols such as `javascript:` unless you turn on `allowDangerousHtml` or `allowDangerousProtocol`. `remark-rehype` drops raw HTML unless you turn on its `allowDangerousHtml`.
- Sanitize the generated HTML with [DOMPurify](https://github.com/cure53/DOMPurify) before you insert it with jQuery `.html()`, Vue `v-html`, React `dangerouslySetInnerHTML`, or an ASP.NET Core `<%= %>` template. This keeps the page safe if the converter or its options change later.
- In Angular, bind the HTML with `[innerHTML]`, which Angular sanitizes by default. Do not pass message HTML through `DomSanitizer.bypassSecurityTrustHtml()`: that turns the sanitizer off. If you must keep something the sanitizer strips, such as inline styles, run DOMPurify on the HTML before the bypass.

Install:
```bash
npm install micromark dompurify
# or
npm install unified remark-parse remark-rehype rehype-stringify dompurify
```

---

## Using `micromark` in `messageTemplate`

### jQuery

```html
<!-- index.html — load as ES modules -->
<script type="module">
    import { micromark } from 'https://esm.sh/micromark@3.2.0?bundle';
    import DOMPurify from 'https://esm.sh/dompurify@3.5.1?bundle';
    window.micromark = micromark;
    window.DOMPurify = DOMPurify;
</script>
```

The `micromark` import is the snippet from the official DevExpress documentation. It loads code from a third-party CDN each time the page opens, so use it for a quick start. For production, add `micromark` and `dompurify` to the app's bundle (`npm install micromark dompurify`) and import them as in the Angular, Vue, and React sections; a strict Content Security Policy (`script-src 'self'`) blocks CDN imports anyway. The versions are pinned so that a new release cannot change what runs.

```js
// index.js
$('#chat').dxChat({
    onMessageEntered({ component, message }) {
        component.renderMessage(message);
    },
    messageTemplate(data, element) {
        const html = DOMPurify.sanitize(micromark(data.message.text ?? ''));
        $('<div>').html(html).appendTo(element);
    }
});
```

### Angular

```bash
npm install micromark
```

```html
<!-- app.html -->
<dx-chat
    [user]="currentUser"
    [dataSource]="chatDataSource"
    [reloadOnChange]="false"
    (onMessageEntered)="onMessageEntered($event)"
    messageTemplate="messageTemplate">
    <div *dxTemplate="let data of 'messageTemplate'">
        <div [innerHTML]="toHtml(data.message.text)"></div>
    </div>
</dx-chat>
```

```ts
// app.ts — chatDataSource and onMessageEntered: see messages.md (Rendering a Sent Message — Angular)
import { micromark } from 'micromark';

toHtml(text: string): string {
    // Strip wrapping <p> tags for inline rendering
    return micromark(text ?? '').replace(/^<p>/, '').replace(/<\/p>\n?$/, '');
}
```

Angular's `[innerHTML]` sanitizer removes `<script>` elements and event-handler attributes here, so this sample needs no DOMPurify.

### Vue (Composition API + TypeScript)

```bash
npm install micromark dompurify
```

```vue
<template>
    <DxChat
        :items="messages"
        @message-entered="onMessageEntered"
        message-template="messageTemplate"
    >
        <template #messageTemplate="{ data }">
            <div v-html="toHtml(data.message.text)" />
        </template>
    </DxChat>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import { DxChat, type DxChatTypes } from 'devextreme-vue/chat';
import { micromark } from 'micromark';
import DOMPurify from 'dompurify';

const messages = ref<DxChatTypes.Message[]>([]);

function onMessageEntered(e: DxChatTypes.MessageEnteredEvent) {
    messages.value = [...messages.value, e.message];
}

function toHtml(text: string): string {
    return DOMPurify.sanitize(micromark(text ?? '').replace(/^<p>/, '').replace(/<\/p>\n?$/, ''));
}
</script>
```

### React (TSX)

```bash
npm install micromark dompurify
```

```tsx
import { useCallback, useState } from 'react';
import { Chat, type ChatTypes } from 'devextreme-react/chat';
import { micromark } from 'micromark';
import DOMPurify from 'dompurify';

function MessageBubble({ data }: { data: { message: ChatTypes.Message } }) {
    const html = DOMPurify.sanitize(micromark(data.message.text ?? '').replace(/^<p>/, '').replace(/<\/p>\n?$/, ''));
    return <div dangerouslySetInnerHTML={{ __html: html }} />;
}

const renderMessage = (data: { message: ChatTypes.Message }) => <MessageBubble data={data} />;

function App() {
    const [messages, setMessages] = useState<ChatTypes.Message[]>([]);

    const onMessageEntered = useCallback((e: ChatTypes.MessageEnteredEvent) => {
        setMessages(prev => [...prev, e.message]);
    }, []);

    return (
        <Chat
            items={messages}
            onMessageEntered={onMessageEntered}
            messageRender={renderMessage}
        />
    );
}
```

### ASP.NET Core Controls

```cshtml
@section ExternalDependencies {
    <script type="module">
        import { micromark } from 'https://esm.sh/micromark@3.2.0?bundle';
        import DOMPurify from 'https://esm.sh/dompurify@3.5.1?bundle';
        window.micromark = micromark;
        window.DOMPurify = DOMPurify;
    </script>
}

@(Html.DevExtreme().Chat()
    .ID("chat")
    .OnMessageEntered("function(e) { e.component.renderMessage(e.message); }")
    .MessageTemplate(@<text>
        <div><%= toHtml(message.text) %></div>
    </text>)
)

<script>
    function toHtml(text) {
        return DOMPurify.sanitize(micromark(text || '').replace(/^<p>/, '').replace(/<\/p>\n?$/, ''));
    }
</script>
```

Template expressions use ERB-style tags. `<%= %>` writes the value without encoding, which is what rendered HTML needs; that is why `toHtml` sanitizes it first. Initial messages go in `.Items(...)`; for store-backed data use `.DataSource(...)` instead, never both (see [messages.md](messages.md)).

This uses the same CDN pattern as the jQuery section, so the production note there applies here too.

---

## Using `unified` + `remark` + `rehype` (full-featured)

```bash
npm install unified remark-parse remark-rehype rehype-stringify dompurify
```

```ts
// Utility function (framework-agnostic)
import { unified } from 'unified';
import remarkParse from 'remark-parse';
import remarkRehype from 'remark-rehype';
import rehypeStringify from 'rehype-stringify';
import DOMPurify from 'dompurify';

export async function markdownToHtml(markdown: string): Promise<string> {
    const file = await unified()
        .use(remarkParse)
        .use(remarkRehype)
        .use(rehypeStringify)
        .process(markdown);
    return DOMPurify.sanitize(String(file));
}
```

Use this inside `messageTemplate` or a custom rendering function just like the `micromark` examples above, but call it asynchronously and update the rendered element once the Promise resolves.
