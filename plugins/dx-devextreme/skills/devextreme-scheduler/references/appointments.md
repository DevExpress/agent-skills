# Appointments

## Appointment Types

| Type | Description | Key Fields |
|---|---|---|
| One-time | Single occurrence with explicit start/end | `startDate`, `endDate` |
| All-day | Spans the full day (no time) | `allDay: true` (or mapped via `allDayExpr`) |
| Recurring | Repeats per iCalendar RRULE | `recurrenceRule`, optionally `recurrenceException` |

---

## One-Time Appointments

```ts
const appointments = [
    {
        text: 'Team Meeting',
        startDate: new Date('2026-05-05T09:00:00.000Z'),
        endDate:   new Date('2026-05-05T10:00:00.000Z')
    },
    {
        text: 'Lunch',
        startDate: new Date('2026-05-05T12:00:00.000Z'),
        endDate:   new Date('2026-05-05T13:00:00.000Z')
    }
];
```

---

## All-Day Appointments

Set `allDay: true` (or the mapped field) to span the full all-day row:

```ts
{
    text: 'Company Holiday',
    startDate: new Date('2026-05-25T00:00:00.000Z'),
    endDate:   new Date('2026-05-25T00:00:00.000Z'),
    allDay: true
}
```

Control the all-day panel visibility:

```js
$('#scheduler').dxScheduler({ showAllDayPanel: true });
```

---

## Recurring Appointments

Set `recurrenceRule` to an [iCalendar RFC 2445](https://tools.ietf.org/html/rfc2445#section-4.3.10) RRULE string.

### Common RRULE Examples

| Pattern | RRULE |
|---|---|
| Daily | `FREQ=DAILY` |
| Every weekday | `FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR` |
| Weekly on Tuesday and Friday, 10 times | `FREQ=WEEKLY;BYDAY=TU,FR;COUNT=10` |
| Monthly on the 15th | `FREQ=MONTHLY;BYMONTHDAY=15` |
| Yearly | `FREQ=YEARLY` |
| Until a date | `FREQ=DAILY;UNTIL=20261231T000000Z` |
| Every 2 weeks | `FREQ=WEEKLY;INTERVAL=2` |

```ts
{
    text: 'Weekly Standup',
    startDate: new Date('2026-05-05T09:00:00.000Z'),
    endDate:   new Date('2026-05-05T09:30:00.000Z'),
    recurrenceRule: 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR'
}
```

### Excluding Occurrences

`recurrenceException` holds a comma-separated list of ISO 8601 UTC datetimes for excluded occurrences:

```ts
{
    text: 'Daily Standup',
    startDate: new Date('2026-05-04T09:00:00.000Z'),
    endDate:   new Date('2026-05-04T09:30:00.000Z'),
    recurrenceRule: 'FREQ=DAILY',
    recurrenceException: '20260507T090000Z,20260508T090000Z' // skip Wed and Thu
}
```

### Editing Recurrence Behavior

Control how the Scheduler handles edits to recurring appointments:

```js
$('#scheduler').dxScheduler({
    recurrenceEditMode: 'dialog'    // 'dialog' | 'occurrence' | 'series'
});
```

| Value | Behavior |
|---|---|
| `'dialog'` | Asks user: edit this occurrence or all? (default) |
| `'occurrence'` | Always edits only this occurrence |
| `'series'` | Always edits the whole series |

---

## Appointment Data Fields (Full Reference)

| Field | Type | Description |
|---|---|---|
| `text` | string | Title (overridden by `textExpr`) |
| `startDate` | Date / string | Start time (ISO 8601 string recommended) |
| `endDate` | Date / string | End time |
| `allDay` | boolean | All-day flag |
| `recurrenceRule` | string | iCalendar RRULE |
| `recurrenceException` | string | Excluded occurrence datetimes (comma-separated ISO UTC) |
| `description` | string | Optional description shown in the edit form |
| `startDateTimeZone` | string | IANA timezone for start date |
| `endDateTimeZone` | string | IANA timezone for end date |
| `disabled` | boolean | Renders appointment as non-editable |
| `hidden` | boolean | Hides appointment from all views |

---

## Getting Occurrences Programmatically

Use `getOccurrences(startDate, endDate, appointments)` to expand recurring appointments into a flat list of occurrences within a date range. Useful for overlap detection or data export.

```ts
// TypeScript — overlap detection before adding or moving
import Scheduler, { type Appointment, type AppointmentAddingEvent, type AppointmentUpdatingEvent } from 'devextreme/ui/scheduler';

interface Candidate { id?: number; startDate: Date; endDate: Date; allDay?: boolean }

// The UI saves an all-day appointment with the same start and end (midnight), and the
// Scheduler shows it from its start day through its end day: compare whole days.
function toRange(startDate: Date, endDate: Date, allDay?: boolean): { start: Date; end: Date } {
    const start = new Date(startDate);
    const end = new Date(endDate);
    if (allDay) {
        start.setHours(0, 0, 0, 0);
        end.setHours(24, 0, 0, 0);
    }
    return { start, end };
}

function hasOverlap(instance: Scheduler, candidate: Candidate): boolean {
    const range = toRange(candidate.startDate, candidate.endDate, candidate.allDay);
    // Query whole days, so all-day appointments are found and the range is never empty.
    const from = new Date(range.start);
    from.setHours(0, 0, 0, 0);
    const to = new Date(range.end);
    to.setHours(24, 0, 0, 0);
    // While an appointment is being moved, items() still holds its old version: leave it out.
    const others = instance.getDataSource().items().filter((item) => candidate.id === undefined || item.id !== candidate.id);
    return instance.getOccurrences(from, to, others).some((item) => {
        const other = toRange(item.startDate, item.endDate, item.appointmentData.allDay);
        return other.start < range.end && range.start < other.end;
    });
}

// Set while a refused add is still being processed (see the note below the sample).
let addRefused = false;

function onAppointmentAdding(e: AppointmentAddingEvent): void {
    const { id, startDate, endDate, allDay } = e.appointmentData;
    if (startDate && endDate) {
        e.cancel = hasOverlap(e.component, { id, startDate: new Date(startDate), endDate: new Date(endDate), allDay });
    }
    if (e.cancel === true) {
        addRefused = true;
        setTimeout(() => { addRefused = false; });
    }
}

function onAppointmentUpdating(e: AppointmentUpdatingEvent): void {
    const newData = e.newData as Appointment;
    const oldData = e.oldData as Appointment;
    // A moved occurrence was refused: refuse the series update that would remove it.
    if (addRefused && newData.recurrenceException !== oldData.recurrenceException) {
        e.cancel = true;
        return;
    }
    const { id, startDate, endDate, allDay } = newData;
    if (startDate && endDate) {
        e.cancel = hasOverlap(e.component, { id, startDate: new Date(startDate), endDate: new Date(endDate), allDay });
    }
}
```

`id` here is the store's key field; use your own key name. The move check needs a key field: without one, a move within the appointment's own slot counts as an overlap.

Moving one occurrence of a recurring series (`recurrenceEditMode: 'occurrence'`, or "Edit appointment" in the dialog) fires `onAppointmentAdding` for the moved occurrence and then, in the same task, `onAppointmentUpdating` for the series with a new `recurrenceException`. If only the add is cancelled, the occurrence disappears from the series, so the sample cancels both. The moved occurrence carries the series key only when `dataSource` is a plain array. With a store, it has no key, so a move that overlaps the occurrence's own old slot is refused.

When the user drags a whole series, `e.newData` holds the new dates of the dragged occurrence, so this checks only that occurrence. To check every occurrence, expand `e.newData` with `getOccurrences` over the range you care about and test each one.

```ts
// Export occurrences in a date window
const start = new Date(2026, 4, 1);
const end   = new Date(2026, 4, 31);
const all   = schedulerInstance.getDataSource().items();
const rows  = schedulerInstance.getOccurrences(start, end, all).map((o) => ({
    subject: o.appointmentData.text,
    start: o.startDate.toISOString(),
    end:   o.endDate.toISOString()
}));
```

---

## Customizing Appointment Appearance

Use `appointmentTemplate` for full visual control.

### jQuery

```js
$('#scheduler').dxScheduler({
    appointmentTemplate(data, index, element) {
        element.append(
            $('<div>').addClass('custom-appt').text(data.appointmentData.text)
        );
    }
});
```

### Angular

```html
<dx-scheduler appointmentTemplate="appointment">
    <div *dxTemplate="let data of 'appointment'" class="custom-appt">
        {{ data.appointmentData.text }}
    </div>
</dx-scheduler>
```

### Vue

```vue
<DxScheduler appointment-template="appointment">
    <template #appointment="{ data }">
        <div class="custom-appt">{{ data.appointmentData.text }}</div>
    </template>
</DxScheduler>
```

### React

```tsx
import { Scheduler, type SchedulerTypes } from 'devextreme-react/scheduler';

// A render function gets the template data itself; a component passed as appointmentComponent gets { data }.
function renderAppointment(info: SchedulerTypes.AppointmentTemplateData) {
    return <div className="custom-appt">{info.appointmentData.text}</div>;
}

<Scheduler appointmentRender={renderAppointment} />
```

### ASP.NET Core Controls

```cshtml
@(Html.DevExtreme().Scheduler()
    .ID("scheduler")
    .AppointmentTemplate(new TemplateName("appointmentTemplate"))
)

@using (Html.DevExtreme().NamedTemplate("appointmentTemplate")) {
    <div class="custom-appt"><%- appointmentData.text %></div>
}
```

> The template receives `{ appointmentData, targetedAppointmentData }`. For recurring appointments, `targetedAppointmentData` contains the specific occurrence dates while `appointmentData` contains the series definition.
