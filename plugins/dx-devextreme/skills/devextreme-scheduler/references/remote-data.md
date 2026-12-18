# Remote Data

## Overview

The Scheduler calls the store's `load` function whenever the view or date changes, and passes the visible range as `loadOptions.startDate` and `loadOptions.endDate`. A `CustomStore` can send that range to the server, so the server returns only what the view needs. The range follows `startDayHour` and `endDayHour`: with hours 8 to 20, a week view gets 08:00 on the first day of the week to 19:59 on the last. An all-day appointment stored at midnight falls outside that range, so widen it to whole days before filtering, as the store below does. If you set `timeZone`, `startDate` and `endDate` are in the Scheduler's time zone, not the browser's: widen the range by one more day on each side.

`remoteFiltering: true` also passes the Scheduler's own filter as `loadOptions.filter` (see [What `remoteFiltering` Changes](#what-remotefiltering-changes)). Stores that pass the filter on to the server, such as `ODataStore` or the `DevExtreme.AspNet.Data` store, need it. The `CustomStore` below sends the range itself and does not.

Either way, the server must return every recurring series, not only appointments whose dates fall in the range. A series is stored once, with the dates of its first occurrence and a `recurrenceRule`, and the Scheduler expands the occurrences on the client. A filter on dates alone hides a weekly meeting that started months before the visible week.

---

## CustomStore with Date-Range Filtering

```ts
// TypeScript — works with any framework
import CustomStore from 'devextreme/data/custom_store';
import type { LoadOptions } from 'devextreme/data';

interface Appointment {
    id: number;
    text: string;
    startDate: string;
    endDate: string;
    allDay?: boolean;
    recurrenceRule?: string;
    recurrenceException?: string;
}

const appointmentStore = new CustomStore<Appointment>({
    key: 'id',
    async load(loadOptions: LoadOptions & { startDate?: Date; endDate?: Date }) {
        const params = new URLSearchParams();
        if (loadOptions.startDate && loadOptions.endDate) {
            // Whole days: midnight on the first visible day to midnight after the last one.
            const from = new Date(loadOptions.startDate);
            from.setHours(0, 0, 0, 0);
            const to = new Date(loadOptions.endDate);
            to.setHours(24, 0, 0, 0);
            params.set('startDate', from.toISOString());
            params.set('endDate', to.toISOString());
        }

        const response = await fetch(`/api/appointments?${params}`);
        if (!response.ok) throw new Error('Failed to load appointments');
        const data: Appointment[] = await response.json();
        return { data };
    },
    async insert(values: Appointment) {
        const response = await fetch('/api/appointments', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(values)
        });
        if (!response.ok) throw new Error('Insert failed');
        return response.json();
    },
    async update(key: number, values: Partial<Appointment>) {
        const response = await fetch(`/api/appointments/${key}`, {
            method: 'PATCH',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(values)
        });
        if (!response.ok) throw new Error('Update failed');
    },
    async remove(key: number) {
        const response = await fetch(`/api/appointments/${key}`, { method: 'DELETE' });
        if (!response.ok) throw new Error('Delete failed');
    }
});
```

---

## Wiring to the Scheduler

### jQuery

```js
$('#scheduler').dxScheduler({
    dataSource: appointmentStore,
    currentDate: new Date(),
    currentView: 'week'
});
```

### Angular

```html
<dx-scheduler
    [dataSource]="appointmentStore"
    [currentDate]="currentDate"
    currentView="week">
</dx-scheduler>
```

```ts
import { Component } from '@angular/core';
import { DxSchedulerComponent } from 'devextreme-angular/ui/scheduler';

@Component({
    standalone: true,
    selector: 'app-root',
    templateUrl: './app.html',
    imports: [DxSchedulerComponent]
})
export class AppComponent {
    currentDate = new Date();
    appointmentStore = appointmentStore; // from above
}
```

### Vue

```vue
<DxScheduler
    :data-source="appointmentStore"
    :current-date="currentDate"
    current-view="week"
/>
```

### React

```tsx
import { Scheduler } from 'devextreme-react/scheduler';

function App() {
    return (
        <Scheduler
            dataSource={appointmentStore}
            defaultCurrentDate={new Date()}
            defaultCurrentView="week"
            height={600}
        />
    );
}
```

### ASP.NET Core Controls

```cshtml
@(Html.DevExtreme().Scheduler()
    .ID("scheduler")
    .DataSource(new JS("appointmentStore"))
    .CurrentDate(DateTime.Now)
    .CurrentView("week")
    .Height(600)
)
```

> **Binding directly to a controller instead of a `CustomStore`?** Use `.Mvc()`/`.WebApi()` only for a controller in the *current* app; use `.RemoteController()` with `.LoadUrl()`/`.InsertUrl()`/`.UpdateUrl()`/`.DeleteUrl()` when the endpoints are absolute URLs on a different site. See the `devextreme-datasource` skill's "Binding to an API on a different site" section — the same distinction applies here as for DataGrid.

---

## What `load` Returns

`load` returns the appointments as an array or as an object with a `data` field; prefer the object, for consistency with other DevExtreme components. `totalCount` is not needed for Scheduler. The first ASP.NET Core endpoint below returns the bare array, and the `CustomStore` above wraps it:

```json
{
    "data": [
        {
            "id": 1,
            "text": "Team Meeting",
            "startDate": "2026-05-05T09:00:00.000Z",
            "endDate": "2026-05-05T10:00:00.000Z",
            "allDay": false
        },
        {
            "id": 2,
            "text": "Weekly Stand-up",
            "startDate": "2026-01-05T09:00:00.000Z",
            "endDate": "2026-01-05T09:15:00.000Z",
            "recurrenceRule": "FREQ=WEEKLY;BYDAY=MO",
            "recurrenceException": "20260504T090000Z"
        }
    ]
}
```

The second item, a series that started in January, is returned for a view of May because the server returns every series, whatever its dates.

These are the default field names. If your rows use others, set the `...Expr` options ([Field Mapping](../SKILL.md#field-mapping-expr-properties)) or map them in `load`, and keep series by your own recurrence column.

---

## Example: ASP.NET Core Endpoint

```csharp
// AppointmentsController.cs
[HttpGet]
public IActionResult GetAppointments([FromQuery] DateTimeOffset startDate, [FromQuery] DateTimeOffset endDate)
{
    // The store sends UTC instants; compare in UTC (this assumes the database stores UTC).
    var from = startDate.UtcDateTime;
    var to = endDate.UtcDateTime;
    var appointments = _db.Appointments
        // Appointments that overlap the range, plus every recurring series whatever its dates.
        .Where(a => (a.StartDate < to && a.EndDate >= from)
                 || !string.IsNullOrEmpty(a.RecurrenceRule))
        .Select(a => new {
            a.Id,
            a.Text,
            // ISO 8601 with Z; "o" alone omits it for dates read back as Unspecified
            StartDate = DateTime.SpecifyKind(a.StartDate, DateTimeKind.Utc).ToString("o"),
            EndDate   = DateTime.SpecifyKind(a.EndDate, DateTimeKind.Utc).ToString("o"),
            a.AllDay,
            a.RecurrenceRule,
            a.RecurrenceException
        })
        .ToList();

    return Ok(appointments); // an array: the CustomStore above wraps it as { data }
}
```

Without the recurrence fields in the projection, a series that passes the filter shows as a single appointment.

To apply the Scheduler's own filter instead (`remoteFiltering: true` and a store that sends `loadOptions.filter`, such as the wrapper's `.Mvc()`/`.WebApi()` data source), load through `DevExtreme.AspNet.Data`:

```csharp
using DevExtreme.AspNet.Data;
using DevExtreme.AspNet.Mvc; // DataSourceLoadOptions, from the DevExtreme.AspNet.Core package

[HttpGet]
public IActionResult GetAppointments(DataSourceLoadOptions loadOptions)
{
    // The filter matches recurring series with ["recurrenceRule", "startswith", "freq"].
    // Lowercasing makes that match FREQ=... on case-sensitive databases such as PostgreSQL;
    // by default DevExtreme.AspNet.Data lowercases only for LINQ to Objects.
    loadOptions.StringToLower = true;
    return Ok(DataSourceLoader.Load(_db.Appointments, loadOptions));
}
```

This endpoint returns the entities as they are. A `DateTime` read back as `Unspecified` serializes without `Z`, so the browser reads it as local time and `recurrenceException` values (UTC, with `Z`) stop matching. Read dates as UTC, for example with an EF Core value converter that sets `DateTimeKind.Utc`.

---

## OData Store

For OData services, use `ODataStore` and set `remoteFiltering: true`, so the store sends the Scheduler's date filter to the service:

```ts
import ODataStore from 'devextreme/data/odata/store';

const oDataStore = new ODataStore({
    url: 'https://my-service.com/odata/Appointments',
    key: 'Id',
    keyType: 'Int32'
});
```

```js
$('#scheduler').dxScheduler({
    dataSource: oDataStore,
    remoteFiltering: true,
    textExpr: 'Subject',
    startDateExpr: 'StartDate',
    endDateExpr: 'EndDate'
});
```

`ODataStore` sends the Scheduler's filter as `$filter`, including a `startswith` on the recurrence field (`recurrenceRuleExpr`) that keeps recurring series. The store lowercases it by default (`filterToLower`), so it matches `FREQ=...` rules. If you set `filterToLower: false` and the service compares strings case-sensitively, recurring series disappear.

---

## Loading Everything (Small Datasets)

If your dataset is small, the server can return every appointment and ignore the range. The Scheduler still calls `load` on each navigation and shows what falls in the view:

```js
$('#scheduler').dxScheduler({
    dataSource: 'https://my-api.com/appointments', // URL — loads all records
    // remoteFiltering: false (default)
});
```

---

## What `remoteFiltering` Changes

| | `remoteFiltering: false` (default) | `remoteFiltering: true` |
|---|---|---|
| `load` is called | On every change of the visible range | Same |
| `loadOptions.startDate`, `loadOptions.endDate` | The visible range | Same |
| `loadOptions.filter` | Not set | The Scheduler's date filter, below |

The date part of the filter, with the field names your `...Expr` options set:

```js
[
    [['endDate', '>=', min], ['startDate', '<', max]],
    'or', ['recurrenceRule', 'startswith', 'freq'],
    'or', [['endDate', min], ['startDate', min]]
]
```

`min` is midnight at the start of the first visible day and `max` is midnight after the last one. The middle clause keeps recurring series. A server that builds its own query from `startDate` and `endDate` must also keep every series, and compare whole days as the `CustomStore` above does.
