# Managing Pages & Tabs — DevExpress ExpressPageControl (VCL)

`TcxPageControl` owns `TcxTabSheet` pages. `TcxTabControl` owns only tab entries (`TcxTab` objects in
`Properties.Tabs`, type `TcxTabs`, a `TStrings` descendant) over one shared area. Adding pages:
[Quick Start](../SKILL.md#quick-start--add-pages-in-code).

## When You Need This

- Add, remove, reorder pages and tabs
- Select a page or tab in code (`ActivePage`, `SelectNextPage`, `TabIndex`)
- Hide a tab (`TabVisible`)
- React to or cancel changes
- Dataset records in a `TcxTabControl`

## Pages Collection (`TcxPageControl`)

# [Delphi](#tab/tabid-delphi)
```delphi
cxPageControl1.Pages[2].PageIndex := 0;        // move the third page to the first position
cxPageControl1.Pages[2].PageControl := nil;    // detach a page (instance stays alive)
cxPageControl1.Pages[0].Free;                  // destroy a page and its tab

for i := 0 to cxPageControl1.PageCount - 1 do  // iterate pages (CurrPage: TcxTabSheet)
  CurrPage := cxPageControl1.Pages[i];
```

# [C++](#tab/tabid-cpp)
```cpp
cxPageControl1->Pages[2]->PageIndex = 0;        // move the third page to the first position
cxPageControl1->Pages[2]->PageControl = NULL;   // detach a page (instance stays alive)
delete cxPageControl1->Pages[0];                // destroy a page and its tab

for (int i = 0; i < cxPageControl1->PageCount; i++)  // iterate pages
{
  TcxTabSheet *CurrPage = cxPageControl1->Pages[i];
}
```

***

## Tabs Collection (`TcxTabControl`)

# [Delphi](#tab/tabid-delphi)
```delphi
with cxTabControl1.Properties.Tabs do
begin
  Add('First Tab');
  Add('Second Tab');
  Insert(0, 'Third Tab');          // insert at the start
  Delete(0);                       // remove by index
  Delete(IndexOf('First Tab'));    // remove by caption
end;
cxTabControl1.Properties.Tabs.Clear;   // remove all

for i := 0 to cxTabControl1.Properties.Tabs.Count - 1 do
  CurrTab := cxTabControl1.Properties.Tabs[i];   // CurrTab: TcxTab; same as .Tabs.Tabs[i]
```

# [C++](#tab/tabid-cpp)
```cpp
TcxTabs *Tabs = cxTabControl1->Properties->Tabs;
Tabs->Add("First Tab");
Tabs->Add("Second Tab");
Tabs->Insert(0, "Third Tab");          // insert at the start
Tabs->Delete(0);                       // remove by index
Tabs->Delete(Tabs->IndexOf("First Tab"));  // remove by caption
Tabs->Clear();                         // remove all

for (int i = 0; i < Tabs->Count; i++)
{
  TcxTab *CurrTab = Tabs->Tabs[i];     // default indexed property needs ->Tabs[] in C++
}
```

***

`TcxTab` members: `Caption`, `ImageIndex`, `Visible`, `Enabled`, `Selected`, `IsMainTab`,
`AllowCloseButton`, `Color`. `TcxTabs.VisibleTabs[i]` / `VisibleTabsCount` cover visible tabs only.

`Insert`/`Delete` before the selected tab keep `Properties.TabIndex`'s **number**, so the selection silently
moves to another tab and `OnChange` does not fire — re-assign `TabIndex` (for example, via `IndexOf`) after
editing the list.

## Selecting a Page or Tab in Code

# [Delphi](#tab/tabid-delphi)
```delphi
cxPageControl1.ActivePageIndex := 1;                  // equivalent to the next line
cxPageControl1.ActivePage := cxPageControl1.Pages[1];
cxPageControl1.SelectNextPage(True);                  // next page (False = previous); wraps around
NextPage := cxPageControl1.FindNextPage(cxPageControl1.ActivePage, True, True); // find, don't activate

with cxTabControl1.Properties do
  TabIndex := Tabs.IndexOf('Alignment');              // select a tab by caption
```

# [C++](#tab/tabid-cpp)
```cpp
cxPageControl1->ActivePageIndex = 1;                  // equivalent to the next line
cxPageControl1->ActivePage = cxPageControl1->Pages[1];
cxPageControl1->SelectNextPage(true);                 // next page (false = previous); wraps around
TcxTabSheet *NextPage = cxPageControl1->FindNextPage(cxPageControl1->ActivePage, true, true);

cxTabControl1->Properties->TabIndex = cxTabControl1->Properties->Tabs->IndexOf("Alignment");
```

***

| Member | Signature / Notes |
|---|---|
| `SelectNextPage` | `procedure SelectNextPage(GoForward: Boolean; CheckTabVisible: Boolean = True);` — `CheckTabVisible = True` skips pages with hidden tabs |
| `FindNextPage` | `function FindNextPage(ACurrentPage: TcxTabSheet; AGoForward, ACheckTabAccessibility: Boolean): TcxTabSheet;` — wraps around; `nil` if no (visible) pages |
| `TcxTabSheet.TabVisible` | `False` hides the page's tab. Setting `ActivePage` to such a page still activates it (visible tabs become deselected) |
| `TcxPageControl.TabCount` | Number of visible tabs |

## Events

| Event | Fires | Cancel |
|---|---|---|
| `TcxTabControl.OnChanging(Sender; var AllowChange: Boolean)` | Before the selected tab changes (also after all tabs are deselected). Not available on `TcxPageControl`; use `OnPageChanging` | `AllowChange := False` |
| `TcxPageControl.OnPageChanging(Sender; NewPage: TcxTabSheet; var AllowChange: Boolean)` | Before the active page changes; reports the target page | `AllowChange := False` |
| `OnChange(Sender)` | After the selected tab/page changed (also when closing/freeing/detaching the active page activates a neighbor) | — |
| `TcxTabSheet.OnShow` / `OnHide` (`TNotifyEvent`) | After a page became visible / was hidden | — |

`OnChanging`/`OnPageChanging` and `OnChange` fire for code changes too (`ActivePage`, `ActivePageIndex`,
`SelectNextPage`, `Properties.TabIndex`); a veto cancels the assignment. These events are published:
write `OnPageChanging = cxPageControl1PageChanging` in a `.dfm`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxPageControl1PageChanging(Sender: TObject; NewPage: TcxTabSheet;
  var AllowChange: Boolean);
begin
  if NewPage.PageIndex = 0 then AllowChange := False; // block navigation to the first page
end;

procedure TForm1.cxTabControl1Changing(Sender: TObject; var AllowChange: Boolean);
begin
  if cxTabControl1.Properties.TabIndex = 1 then AllowChange := False; // can't leave tab 1
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxPageControl1PageChanging(TObject *Sender, TcxTabSheet *NewPage,
  bool &AllowChange)
{
  if (NewPage->PageIndex == 0) AllowChange = false; // block navigation to the first page
}

void __fastcall TForm1::cxTabControl1Changing(TObject *Sender, bool &AllowChange)
{
  if (cxTabControl1->Properties->TabIndex == 1) AllowChange = false; // can't leave tab 1
}
```

***

## Display Dataset Records in a Tab Control

Tabs show a key field; data-aware editors (`TcxDBTextEdit`, `TcxDBMemo`, `TcxDBImage` from
`cxDBEdit`, ExpressEditors; bind via `DataBinding.DataSource`/`DataField`) on the shared area show the current record. Fill tabs on form
creation, then `Locate` the record in `OnChange`. Set `Properties.MultiLine := True` so many tabs wrap.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.FormCreate(Sender: TObject);
begin
  with ADOTable1 do
  begin
    while not Eof do
    begin
      cxTabControl1.Properties.Tabs.Add(FieldByName('Caption').AsString);
      Next;
    end;
    First;
  end;
  cxTabControl1.Properties.TabIndex := 0;
end;

procedure TForm1.cxTabControl1Change(Sender: TObject);
begin
  with cxTabControl1.Properties do
    ADOTable1.Locate('Caption', Tabs[TabIndex].Caption, []);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::FormCreate(TObject *Sender)
{
  for (; !ADOTable1->Eof; ADOTable1->Next())
    cxTabControl1->Properties->Tabs->Add(ADOTable1->FieldByName("Caption")->AsString);
  ADOTable1->First();
  cxTabControl1->Properties->TabIndex = 0;
}

void __fastcall TForm1::cxTabControl1Change(TObject *Sender)
{
  TcxTabControlProperties *P = cxTabControl1->Properties;
  ADOTable1->Locate("Caption", P->Tabs->Tabs[P->TabIndex]->Caption, TLocateOptions());
}
```

***
