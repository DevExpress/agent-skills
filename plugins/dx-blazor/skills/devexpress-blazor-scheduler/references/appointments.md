# Appointments — Blazor Scheduler

Use this reference for how users create and edit appointments, appointment CRUD events and code API, recurring appointments, labels, statuses, the compact form, and form layout items.

## How Users Create and Edit Appointments

Users create and edit appointments with **single clicks**. Describe the interaction like this:

| User goal | Gesture |
|---|---|
| Create an appointment | **Click** an empty cell (drag across cells to span a longer interval) and release the mouse button — the compact form opens. The expand-arrows button opens the pop-up (detailed) form. |
| See appointment details | **Click** the appointment — its tooltip opens. |
| Edit an appointment | Click the appointment, then click **Edit** in the tooltip — the compact form opens. |
| Delete an appointment | Click the appointment, then click **Delete** in the tooltip. |
| Reschedule / resize | Drag the appointment, or (Day, Week, Work Week views) drag its top or bottom border. |

Restrict these gestures with `AllowCreateAppointment`, `AllowEditAppointment`, `AllowDeleteAppointment` (all default to `true`). `AppointmentFormMode` (`SchedulerAppointmentFormMode`: `Both` (default), `CompactEditForm`, `EditForm`) selects which appointment form users get. `ShowAppointmentTooltip="false"` removes the tooltip.

## Appointment CRUD Events

| Event | Fires When |
|---|---|
| `AppointmentInserting` | User saves a new appointment |
| `AppointmentUpdating` | User saves changes to an existing appointment |
| `AppointmentRemoving` | User deletes an appointment |

```razor
<DxScheduler StartDate="@DateTime.Today"
             DataStorage="@DataStorage"
             AppointmentInserting="OnInsert"
             AppointmentUpdating="OnUpdate"
             AppointmentRemoving="OnRemove">
    <DxSchedulerWeekView />
</DxScheduler>

@code {
    List<AppointmentData> Appointments = new();
    DxSchedulerDataStorage DataStorage = null!;

    protected override void OnInitialized() {
        DataStorage = new DxSchedulerDataStorage {
            AppointmentsSource = Appointments,
            AppointmentMappings = new DxSchedulerAppointmentMappings {
                Id = nameof(AppointmentData.Id),
                Type = nameof(AppointmentData.AppointmentType),
                Start = nameof(AppointmentData.StartDate),
                End = nameof(AppointmentData.EndDate),
                Subject = nameof(AppointmentData.Caption),
                AllDay = nameof(AppointmentData.AllDay),
                Description = nameof(AppointmentData.Description),
                Location = nameof(AppointmentData.Location),
                LabelId = nameof(AppointmentData.Label),
                StatusId = nameof(AppointmentData.Status),
                RecurrenceInfo = nameof(AppointmentData.Recurrence)
            }
        };
    }

    async Task OnInsert(SchedulerAppointmentOperationEventArgs e) {
        var appt = (AppointmentData)e.Appointment.SourceObject;
        // In-memory sample only. With a database or service, use the key it returns: Max + 1 duplicates keys on concurrent inserts.
        appt.Id = Appointments.Count > 0 ? Appointments.Max(a => a.Id) + 1 : 1;
        // The Scheduler adds the object to AppointmentsSource after this handler (unless e.Cancel is set).
    }

    async Task OnUpdate(SchedulerAppointmentOperationEventArgs e) {
        // The scheduler updates the source object in-place.
        // Persist changes here if needed (e.g., call db.SaveChangesAsync()).
    }

    async Task OnRemove(SchedulerAppointmentOperationEventArgs e) {
        // The Scheduler removes the object from AppointmentsSource after this handler (unless e.Cancel is set).
        // Delete the record in your database here, if you use one.
    }
}
```

The `*ing` events fire **before** the Scheduler changes `AppointmentsSource`; the matching `*ed` events (`AppointmentInserted`, `AppointmentUpdated`, `AppointmentRemoved`) fire after. Unless the operation is canceled, the Scheduler itself adds the new object to `AppointmentsSource`, applies the update, or removes the deleted object, so use the `*ing` handlers to validate, check that the current user may change the appointment, assign keys, call your service, and set `e.Cancel = true` on failure. A manual `Add` in a handler leaves the same object in the collection twice.

In WebAssembly and Auto render modes, these handlers can run in the browser, so the server API they call must repeat the data and permission checks: see "Bind to a Web API Service" in [Bind Blazor Scheduler to Data](https://docs.devexpress.com/Blazor/404771) and [Validate User Input](https://docs.devexpress.com/Blazor/404263).

## SchedulerAppointmentOperationEventArgs Members

| Member | Type | Description |
|---|---|---|
| `Appointment` | `DxSchedulerAppointmentItem` | The appointment being operated on |
| `Appointment.SourceObject` | `object` | The underlying data object — cast to your type |
| `Cancel` | `bool` | Set to `true` to prevent the operation |

## Managing Appointments in Code

| Operation | Methods and properties | Events |
|---|---|---|
| Create | `DxSchedulerDataStorage.CreateAppointmentItem(bool)`, `DxScheduler.CreateAppointmentAsync(DateTime, DateTime, bool, object)`, `DxScheduler.SaveAppointmentAsync(DxSchedulerAppointmentItem)` | `AppointmentCreating`, `AppointmentCreated`, `AppointmentInserting`, `AppointmentInserted` |
| Get and edit | `DxSchedulerDataStorage.GetAppointmentItemById(object)` | `AppointmentUpdating`, `AppointmentUpdated` |
| Select | `DxScheduler.SelectedAppointment` | `SelectedAppointmentChanged` |
| Remove | `DxSchedulerDataStorage.RemoveAppointment(DxSchedulerAppointmentItem)`, `DxScheduler.DeleteAppointmentAsync(DxSchedulerAppointmentItem)` | `AppointmentRemoving`, `AppointmentRemoved` |

## Recurring Appointments

The Scheduler supports recurrence rules stored as XML in your data model's `Recurrence` field. When the user creates a recurring appointment through the built-in edit form, the recurrence XML is written automatically to `RecurrenceInfo` mapping field.

### Appointment Type Values

| `AppointmentType` value | Meaning |
|---|---|
| `0` | Regular (non-recurring) appointment |
| `1` | Recurring appointment pattern |
| `2` | Occurrence of a recurring pattern |
| `3` | Changed occurrence |
| `4` | Deleted occurrence |

When creating recurring appointments programmatically, set `AppointmentType = 1` and populate the field mapped to `RecurrenceInfo`.

```csharp
var start = DateTime.Today.AddDays(1).AddHours(14);
var end = DateTime.Today.AddDays(1).AddHours(15);

var recurringAppointment = new AppointmentData {
    Id = 3,
    AppointmentType = 1,
    StartDate = start,
    EndDate = end,
    Caption = "Planning Session",
    Description = "Sprint planning",
    Label = 5,
    Status = 1,
    Recurrence = string.Format(
        System.Globalization.CultureInfo.InvariantCulture,
        "<RecurrenceInfo Start=\"{0}\" End=\"{1}\" WeekDays=\"{2}\" Frequency=\"1\" Range=\"0\" Type=\"1\" Id=\"{3}\" />",
        start,
        end,
        1 << (int)start.DayOfWeek,
        Guid.NewGuid())
};
```

This recurrence rule creates a weekly series on the same day of the week as `start`. Use `Range="0"` for a series with no end date.

Use the following recurrence rule shapes for other common patterns:

| Pattern | Rule Body Example |
|---|---|
| Daily | `Type="0" Frequency="3"` |
| Weekly | `Type="1" Frequency="2" WeekDays="16"` |
| Monthly by day number | `Type="2" Frequency="1" WeekOfMonth="0" DayNumber="30"` |
| Monthly by weekday | `Type="2" Frequency="1" WeekOfMonth="1" WeekDays="2"` |
| Yearly by date | `Type="3" Frequency="1" Month="3" WeekOfMonth="0" DayNumber="5"` |
| Yearly by weekday | `Type="3" Frequency="1" Month="3" WeekOfMonth="1" WeekDays="2"` |

Use the following range shapes to define when a series ends:

| Range | Effect |
|---|---|
| `Range="0"` | No end date |
| `Range="1" OccurrenceCount="N"` | End after `N` occurrences |
| `Range="2" End="..."` | End on a specific date |

Changed and deleted occurrences use an exception rule that contains `Id` and `Index` only:

```csharp
"<RecurrenceInfo Id=\"6de79b21-6b16-4dea-9736-c500058ec858\" Index=\"25\"/>"
```

Use the following value mappings when a recurrence prompt requires exact weekday or week position
control:

| `WeekDays` value | Meaning |
|---|---|
| `1` | Sunday |
| `2` | Monday |
| `4` | Tuesday |
| `8` | Wednesday |
| `16` | Thursday |
| `32` | Friday |
| `64` | Saturday |
| `62` | WorkDays |
| `65` | WeekendDays |
| `127` | EveryDay |

| `WeekOfMonth` value | Meaning |
|---|---|
| `0` | None |
| `1` | First |
| `2` | Second |
| `3` | Third |
| `4` | Fourth |
| `5` | Last |

For monthly and yearly rules, `WeekOfMonth="0"` means the rule uses `DayNumber` instead of
`WeekDays`. `DayNumber` accepts values from `1` through `31`. For yearly rules, `Month` accepts
values from `1` through `12`.

If a project uses recurrence objects instead of direct XML strings, use `FromXml(string)` to load
an XML rule and `ToXml()` to serialize it back to the mapped `Recurrence` field.

If recurring appointments use time zones, map the source field with `DxSchedulerAppointmentMappings.TimeZoneId`.

## Labels

Add named labels with colors to appointments: supply your own label objects through `AppointmentLabelsSource` and map their fields with `AppointmentLabelMappings`:

```csharp
public class LabelData {
    public int Id { get; set; }
    public string? Caption { get; set; }
    public System.Drawing.Color Color { get; set; }
}

DataStorage = new DxSchedulerDataStorage {
    // ...
    AppointmentLabelsSource = new List<LabelData> {
        new LabelData { Id = 1, Caption = "Important", Color = System.Drawing.Color.Red },
        new LabelData { Id = 2, Caption = "Meeting",   Color = System.Drawing.Color.Blue },
        new LabelData { Id = 3, Caption = "Personal",  Color = System.Drawing.Color.Green },
    },
    AppointmentLabelMappings = new DxSchedulerAppointmentLabelMappings {
        Id = nameof(LabelData.Id),
        Caption = nameof(LabelData.Caption),
        Color = nameof(LabelData.Color)
        // Or map CSS classes instead: BackgroundCssClass, TextCssClass
    }
};
```

Set the label on an appointment: set the `Label` field (mapped via `LabelId`) to the corresponding label `Id`. If you do not specify a label source and mappings, the Scheduler uses its built-in labels.

## Statuses

Add status indicators (free/busy/tentative) through `AppointmentStatusSource` and `AppointmentStatusMappings`:

```csharp
public class StatusData {
    public int Id { get; set; }
    public string? Caption { get; set; }
    public System.Drawing.Color Color { get; set; }
}

DataStorage = new DxSchedulerDataStorage {
    // ...
    AppointmentStatusSource = new List<StatusData> {
        new StatusData { Id = 0, Caption = "Free",      Color = System.Drawing.Color.LightGray },
        new StatusData { Id = 1, Caption = "Busy",      Color = System.Drawing.Color.DodgerBlue },
        new StatusData { Id = 2, Caption = "Tentative", Color = System.Drawing.Color.Gold },
    },
    AppointmentStatusMappings = new DxSchedulerAppointmentStatusMappings {
        Id = nameof(StatusData.Id),
        Caption = nameof(StatusData.Caption),
        Color = nameof(StatusData.Color)
        // Or map a CSS class instead: CssClass
    }
};
```

## Compact Form Settings

`DxSchedulerCompactFormSettings` only configures the size and style of the compact form popup (`Width`, `Height`, `MinWidth`, `MinHeight`, `MaxWidth`, `MaxHeight`, `CssClass`). Place it inside `PopupSettings`:

```razor
<DxScheduler DataStorage="@DataStorage">
    <Views>
        <DxSchedulerWeekView />
    </Views>
    <PopupSettings>
        <DxSchedulerCompactFormSettings Width="600px" MinHeight="350px" />
    </PopupSettings>
</DxScheduler>
```

To choose which fields the compact form shows, declare `AppointmentCompactFormLayout` with the form layout items you need:

```razor
<DxScheduler DataStorage="@DataStorage">
    <Views>
        <DxSchedulerWeekView />
    </Views>
    <AppointmentCompactFormLayout Context="formInfo">
        <DxSchedulerSubjectFormLayoutItem />
        <DxSchedulerDescriptionFormLayoutItem />
        <DxSchedulerLabelFormLayoutItem />
    </AppointmentCompactFormLayout>
</DxScheduler>
```

## Form Layout Items

`AppointmentCompactFormLayout` and `AppointmentFormLayout` accept predefined layout items (`DxSchedulerSubjectFormLayoutItem`, `DxSchedulerStartDateFormLayoutItem`, `DxSchedulerDescriptionFormLayoutItem`, ...) and `DxSchedulerCustomFormLayoutItem` (content in its `Template`). All of them share these properties:

`Caption`, `CaptionCssClass`, `CssClass`, `IconCssClass`, `ShowIcon`, `Visible`, `BeginRow`, `ColSpanXs` / `ColSpanSm` / `ColSpanMd` / `ColSpanLg` / `ColSpanXl`.

Captions render above the editors in both the compact form and the pop-up form. To place captions beside the editors, use custom CSS through `CssClass` / `CaptionCssClass`, or a `DxSchedulerCustomFormLayoutItem` whose `Template` renders its own label and editor. To widen the form, set `Width` on `DxSchedulerFormSettings` / `DxSchedulerCompactFormSettings` inside `PopupSettings`.
