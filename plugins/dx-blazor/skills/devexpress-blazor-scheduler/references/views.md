# Views — Blazor Scheduler

When you need to: choose a view type; configure work hours; control the time scale; customize appointment templates and read their `context`; answer questions about the time ruler; navigate between dates.

## Available Views

Nest view components inside `DxScheduler`. Multiple views can be declared — the scheduler toolbar lets users switch between them:

```razor
<DxScheduler StartDate="@DateTime.Today" DataStorage="@DataStorage">
    <DxSchedulerDayView />
    <DxSchedulerWeekView ShowWorkTimeOnly="true" />
    <DxSchedulerWorkWeekView />
    <DxSchedulerMonthView />
    <DxSchedulerTimelineView />
</DxScheduler>
```

## View Types

| Component | SchedulerViewType | Description |
|---|---|---|
| `DxSchedulerDayView` | `Day` | One day or several (`DayCount`) with time-slot rows (`TimeScale`) |
| `DxSchedulerWeekView` | `Week` | 7-day week grid |
| `DxSchedulerWorkWeekView` | `WorkWeek` | Monday–Friday, business week |
| `DxSchedulerMonthView` | `Month` | Full month calendar |
| `DxSchedulerTimelineView` | `Timeline` | Horizontal time axis for resources |

## DxSchedulerDayView Properties

| Property | Type | Description |
|---|---|---|
| `ShowWorkTimeOnly` | `bool` | Show only work hours (hides off-hours) |
| `WorkTime` | `DxSchedulerTimeSpanRange` | Define work hours start/end |
| `TimeScale` | `TimeSpan` | Time interval of one time slot (row) |
| `DayCount` | `int` | Number of days visible at once |
| `VisibleTime` | `DxSchedulerTimeSpanRange` | Visible time range. Used only when `ShowWorkTimeOnly` is `false`; with `ShowWorkTimeOnly="true"` the view shows `WorkTime` and ignores `VisibleTime` |

> `VerticalAppointmentTemplate` exists only on Day, Week and Work Week views. Month and Timeline views have only `HorizontalAppointmentTemplate`: a `<VerticalAppointmentTemplate>` inside `DxSchedulerMonthView` builds with warning RZ10012 and fails at runtime with `InvalidOperationException` (the view has no `ChildContent`).

> **Appointment template context.** Inside `HorizontalAppointmentTemplate` / `VerticalAppointmentTemplate` the `context` is a `DxSchedulerAppointmentView`. Read the appointment's data from `context.Appointment` (`Subject`, `Location`, `Description`, `Start`, `End`, `AllDay`; `context.Text` is the subject too, but `context.Appointment` gives every field). Other members: `context.Label`, `context.Status`, `context.Resource`, `context.CustomFields`.

```razor
<DxSchedulerMonthView>
    <HorizontalAppointmentTemplate>
        <div class="px-1">@context.Appointment.Subject (@context.Appointment.Location)</div>
    </HorizontalAppointmentTemplate>
</DxSchedulerMonthView>
```

> **The time ruler (the hour labels on the left of Day / Week / Work Week views) cannot be customized through the public API.** With a 15-minute `TimeScale` only the hour labels are shown, and there is no setting to show minute labels, change their format, or template them. `TimeCellTemplate` customizes the cells of the grid, **not** the ruler labels — use it for the grid cells only. Say the ruler is not customizable; the only known workaround is custom CSS that targets internal `dxbl-sc-*` classes, which are not public API and may break after an update.

## DxSchedulerWeekView Properties

| Property | Type | Description |
|---|---|---|
| `ShowWorkTimeOnly` | `bool` | Show only work hours |
| `WorkTime` | `DxSchedulerTimeSpanRange` | Work hours range |
| `TimeScale` | `TimeSpan` | Time interval of one time slot (row) |

## DxSchedulerMonthView Properties

| Property | Type | Description |
|---|---|---|
| `CellMinWidth` | `int` | Base width of a day cell, in pixels |
| `MonthCount` | `int` | Number of months displayed |
| `ShowWorkDaysOnly` | `bool` | Hide non-work days |

## DxSchedulerTimelineView Properties

| Property | Type | Description |
|---|---|---|
| `Duration` | `TimeSpan` | Time interval displayed in the view (default: 24 hours). Should be greater than `Unit * UnitCount` of the timescales, otherwise appointment durations may be displayed incorrectly |
| `Scales` | `RenderFragment` | Collection of `DxSchedulerTimeScale` components shown at the top of the view |
| `CellMinWidth` | `int` | Base width of a single timescale division, in pixels |

`DxSchedulerTimelineView` has no `DayCount` or `CellDuration` properties. Set the displayed interval with `Duration` and the divisions with `DxSchedulerTimeScale` (`Unit` is a `SchedulerTimeScaleUnit` value; `UnitCount` is the number of units per division):

```razor
<DxSchedulerTimelineView Duration="@TimeSpan.FromDays(7)" CellMinWidth="100">
    <Scales>
        <DxSchedulerTimeScale Unit="SchedulerTimeScaleUnit.Day" UnitCount="1" />
        <DxSchedulerTimeScale Unit="SchedulerTimeScaleUnit.Hour" UnitCount="6" />
    </Scales>
</DxSchedulerTimelineView>
```

## Examples

### Day View — Custom Work Hours

```razor
<DxSchedulerDayView ShowWorkTimeOnly="true"
                    WorkTime="@(new DxSchedulerTimeSpanRange(
                        TimeSpan.FromHours(8),
                        TimeSpan.FromHours(18)))"
                    TimeScale="@TimeSpan.FromMinutes(15)" />
```

### Active View Control

Set the initial view type:

```razor
<DxScheduler StartDate="@DateTime.Today"
             DataStorage="@DataStorage"
             ActiveViewType="SchedulerViewType.Month">
    <DxSchedulerWeekView />
    <DxSchedulerMonthView />
</DxScheduler>
```

### Single View (no toolbar switcher)

If only one view is declared, the view-switching toolbar disappears automatically:

```razor
<DxScheduler DataStorage="@DataStorage" StartDate="@DateTime.Today">
    <DxSchedulerMonthView />
</DxScheduler>
```

## Date Navigation

The Scheduler includes a built-in navigation toolbar with Previous/Today/Next buttons when running in an interactive render mode. Use `StartDate` to set the initial date:

```razor
<DxScheduler StartDate="@new DateTime(2024, 6, 1)"
             DataStorage="@DataStorage">
    <DxSchedulerWeekView />
</DxScheduler>
```

For two-way binding on the current date:

```razor
<DxScheduler @bind-StartDate="CurrentDate" DataStorage="@DataStorage">
    <DxSchedulerWeekView />
</DxScheduler>

@code {
    DateTime CurrentDate { get; set; } = DateTime.Today;
}
```
