# Rendering Messages, Typing Indicators, and Alerts

## Rendering a Sent Message

When the user submits a message, `onMessageEntered` fires with the new `Message` object at `e.message`. Add it to the displayed messages yourself, as shown below for each framework. With a `dataSource`, the Chat also passes the message to `store.insert()`, but with `reloadOnChange` set to `false` it shows the message only when you push it to the store.

**Pattern differences by framework:**

| Framework | How to render |
|---|---|
| jQuery | Call `e.component.renderMessage(e.message)` |
| ASP.NET Core | Call `e.component.renderMessage(e.message)`; for store-backed data, push into a client-side `DataSource` (see the end of this file) |
| Angular | Keep the messages in a `signal` bound to `[items]`, or use `DataSource` + `CustomStore` and push via `store.push([{ type: 'insert', data }])` |
| Vue | Spread `e.message` into a new reactive array |
| React | Call `setState(prev => [...prev, e.message])` |

### jQuery

```js
$('#chat').dxChat({
    user: currentUser,
    items: messages,
    onMessageEntered({ component, message }) {
        component.renderMessage(message);
    }
});
```

> In jQuery, use `renderMessage()` — updating `items` after initialization does not work reliably. `renderMessage()` only renders the message in the UI; it does not add it to a store. With a `dataSource`, push messages through `dataSource.store().push([{ type: 'insert', data }])`.

### Angular

> **`[items]` needs a change that Angular detects.** `onMessageEntered` runs inside Angular's zone, so a new array bound to `[items]` renders in zone.js apps. In zoneless apps and OnPush components (the default in current Angular), a plain field that changes in a `setTimeout` or promise callback is not re-rendered. Keep the messages in a `signal` and replace the array on every change (see the `[items]` example below).
>
> **For store-backed chats, use `[dataSource]` backed by a `CustomStore`.** Calling `store.push()` updates the widget directly, with no change detection, `ChangeDetectorRef`, or `instance.option()` call needed. This is the pattern used in the official DevExtreme AI and Chatbot Integration demo.

```html
<dx-chat
    [user]="currentUser"
    [dataSource]="chatDataSource"
    [reloadOnChange]="false"
    (onMessageEntered)="onMessageEntered($event)">
</dx-chat>
```

> **`[reloadOnChange]="false"` is required** when using `store.push()` to update the UI.
> With the default `true`, the Chat also reloads the whole list from `load()` after every
> message the user sends, on top of your push, so the sent message appears twice until the next reload.
> Sources: [reloadOnChange](https://js.devexpress.com/Documentation/ApiReference/UI_Components/dxChat/Configuration/#reloadOnChange) (the Chat calls the store's `insert` for a sent message, then reloads), [E4011](https://js.devexpress.com/Documentation/ApiReference/Data_Layer/Errors_and_Warnings/#E4011) (a CustomStore method that is not implemented).

```ts
import { DataSource, CustomStore } from 'devextreme-angular/common/data';
import type { DxChatTypes } from 'devextreme-angular/ui/chat';

// Set up once (e.g. as class fields):
private store: DxChatTypes.Message[] = [];

// DxChat calls store.insert() for every message the user sends. A CustomStore without
// 'insert' throws E4011 and the message is not rendered. Keep 'insert' a no-op:
// insertMessage() below is the only place that records a message and updates the UI.
private customStore = new CustomStore({
    key: 'id',
    load: () => Promise.resolve([...this.store]),
    insert: (message: DxChatTypes.Message) => Promise.resolve(message),
});

chatDataSource = new DataSource({ store: this.customStore, paginate: false });

// Records and shows a message. The store is keyed by `id`, so a message without one gets one.
private insertMessage(data: DxChatTypes.Message) {
    const message = { id: crypto.randomUUID(), ...data };
    this.store.push(message);
    this.chatDataSource.store().push([{ type: 'insert', data: message }]);
}

onMessageEntered(e: DxChatTypes.MessageEnteredEvent) {
    this.insertMessage(e.message);
}
```

> To update an existing message (e.g. streaming): `store.push([{ type: 'update', key: id, data: { text } }])`.
> To delete a message: `store.push([{ type: 'remove', key: id }])`.

#### `[items]` with a signal

```ts
messages = signal<DxChatTypes.Message[]>([]);

onMessageEntered(e: DxChatTypes.MessageEnteredEvent) {
    this.messages.update(list => [...list, e.message]);
}
```

```html
<dx-chat
    [user]="currentUser"
    [items]="messages()"
    (onMessageEntered)="onMessageEntered($event)">
</dx-chat>
```

### Vue (Composition API + TypeScript)

```vue
<template>
    <DxChat
        :user="currentUser"
        :items="messages"
        @message-entered="onMessageEntered"
    />
</template>

<script setup lang="ts">
import { ref } from 'vue';
import { DxChat, type DxChatTypes } from 'devextreme-vue/chat';

const messages = ref<DxChatTypes.Message[]>([]);

function onMessageEntered(e: DxChatTypes.MessageEnteredEvent) {
    messages.value = [...messages.value, e.message];
}
</script>
```

### React (TSX + hooks)

```tsx
import { useCallback, useState } from 'react';
import { Chat, type ChatTypes } from 'devextreme-react/chat';

function App() {
    const [messages, setMessages] = useState<ChatTypes.Message[]>([]);

    const onMessageEntered = useCallback((e: ChatTypes.MessageEnteredEvent) => {
        setMessages(prev => [...prev, e.message]);
    }, []);

    return (
        <Chat
            user={currentUser}
            items={messages}
            onMessageEntered={onMessageEntered}
        />
    );
}
```

### ASP.NET Core Controls

```cshtml
@(Html.DevExtreme().Chat()
    .ID("chat")
    .User(user => user.Id("1").Name("Alice"))
    .Items(items => {
        items.Add()
            .Author(author => author.Id("2").Name("Support Bot"))
            .Timestamp(DateTime.Now)
            .Text("Hello! How can I help you today?");
    })
    .OnMessageEntered("function(e) { e.component.renderMessage(e.message); }")
)
``` 

---

## Typing Indicator

Set `typingUsers` to an array of `User` objects to show a "... is typing" indicator. Clear it (empty array) when the response is ready.

### jQuery

```js
const chat = $('#chat').dxChat({ /* ... */ }).dxChat('instance');

function simulateResponse() {
    // Show indicator
    chat.option('typingUsers', [bot]);

    setTimeout(() => {
        // Clear indicator and render response
        chat.option('typingUsers', []);
        chat.renderMessage({
            author: bot,
            timestamp: Date.now(),
            text: 'Here is my response!'
        });
    }, 1500);
}
```

### Angular

```ts
typingUsers = signal<DxChatTypes.User[]>([]);

showTyping() {
    this.typingUsers.set([this.bot]);
    setTimeout(() => {
        this.typingUsers.set([]);
        this.insertMessage({
            author: this.bot,
            timestamp: Date.now(),
            text: 'Here is my response!'
        });
    }, 1500);
}
```

```html
<dx-chat
    [typingUsers]="typingUsers()"
    [dataSource]="chatDataSource"
    [reloadOnChange]="false">
</dx-chat>
```

> Use the same `chatDataSource` / `insertMessage()` helper from the [Rendering a Sent Message — Angular](#angular) section above. `typingUsers` is a `signal` for the same reason: after the `setTimeout`, a plain field is not re-rendered in zoneless or OnPush components, and the indicator stays on screen. With `[items]`, write the new array to the `messages` signal inside the `setTimeout`.

### Vue

```vue
<DxChat v-model:typing-users="typingUsers" :items="messages" />
```

```ts
const typingUsers = ref<User[]>([]);

function showTyping() {
    typingUsers.value = [bot];
    setTimeout(() => {
        typingUsers.value = [];
        messages.value = [...messages.value, { author: bot, timestamp: Date.now(), text: 'Response!' }];
    }, 1500);
}
```

### React

```tsx
const [typingUsers, setTypingUsers] = useState<User[]>([]);

function showTyping() {
    setTypingUsers([bot]);
    setTimeout(() => {
        setTypingUsers([]);
        setMessages(prev => [...prev, { author: bot, timestamp: Date.now(), text: 'Response!' }]);
    }, 1500);
}

<Chat typingUsers={typingUsers} items={messages} />
```

### ASP.NET Core Controls

```cshtml
@(Html.DevExtreme().Chat()
    .ID("chat")
    .OnInitialized("chatInitialized")
)
<script>
    var chat;
    function chatInitialized(e) {
        chat = e.component;
    }
    function simulateResponse() {
        // Show typing indicator
        chat.option('typingUsers', [bot]);

        setTimeout(() => {
            // Clear indicator and render response
            chat.option('typingUsers', []);
            chat.renderMessage({
                author: bot,
                timestamp: Date.now(),
                text: 'Here is my response!'
            });
        }, 1500);
    }
</script>
```

---

## Alerts

`alerts` are system-level notifications displayed at the bottom of the message list (e.g., "Session expired", "Connection lost"). They do not come from a user.

```ts
// Alert shape
interface Alert {
    id: string | number;
    message: string;
}
```

### jQuery

```js
chat.option('alerts', [{ id: 1, message: 'Session expired. Please refresh.' }]);

// Clear alerts
chat.option('alerts', []);
```

### Angular

```html
<dx-chat [(alerts)]="alerts" [(disabled)]="isDisabled"></dx-chat>
```

```ts
alerts: DxChatTypes.Alert[] = [];
isDisabled = false;

expireSession() {
    this.alerts = [{ id: 1, message: 'Session expired.' }];
    this.isDisabled = true;
}
```

### Vue

```vue
<DxChat v-model:alerts="alerts" v-model:disabled="isDisabled" />
```

```ts
const alerts = ref<Alert[]>([]);
const isDisabled = ref(false);

function expireSession() {
    alerts.value = [{ id: 1, message: 'Session expired.' }];
    isDisabled.value = true;
}
```

### React

```tsx
const [alerts, setAlerts] = useState<Alert[]>([]);
const [isDisabled, setIsDisabled] = useState(false);

function expireSession() {
    setAlerts([{ id: 1, message: 'Session expired.' }]);
    setIsDisabled(true);
}

<Chat alerts={alerts} disabled={isDisabled} />
```

---

## Using `dataSource` Instead of `items`

For store-backed data, pass a `DataSource` or `Store` instance to `dataSource` instead of `items`.

> **Do not use both `items` and `dataSource` on the same instance.**

```ts
import DataSource from 'devextreme/data/data_source';
import ArrayStore from 'devextreme/data/array_store';

const chatDataSource = new DataSource({
    store: new ArrayStore({ key: 'id', data: messageHistory }),
    reshapeOnPush: true
});
```

```js
// jQuery
$('#chat').dxChat({ dataSource: chatDataSource });
```

```cshtml
@(Html.DevExtreme().Chat()
    .ID("chat")
    .DataSource(new JS("dataSource"))
    .ReloadOnChange(false)
    .OnMessageEntered("chat_onMessageEntered")
)

<script>
    const messages = [];

    const dataSource = new DevExpress.data.DataSource({
        store: new DevExpress.data.CustomStore({
            key: 'id',
            load: () => Promise.resolve([...messages]),
            // The Chat calls insert() for every sent message; insertMessage() below records it
            insert: (message) => Promise.resolve(message)
        }),
        paginate: false
    });

    // Records a message and shows it, with the same id in both places
    function insertMessage(data) {
        const message = { id: new DevExpress.data.Guid().toString(), ...data };
        messages.push(message);
        dataSource.store().push([{ type: 'insert', data: message }]);
    }

    function chat_onMessageEntered({ message }) {
        insertMessage(message);
    }
</script>
```
