# Moving Tiles Between Controls — DevExpress ExpressTileControl (VCL)

Within one control, `Item.Move(AGroup, AIndex)` and the group API in [groups-and-items.md](groups-and-items.md) are enough.

## When You Need This

- Move a tile into a group of another `TdxTileControl` (for example, a Tile Bar drop-down menu)
- A tile vanished after `Move`, leaving an empty slot

## Move a Tile to Another Control

A tile belongs to the control that created it: `Move`/`Group`/`Add` with a group of **another** control
compile and raise no error, but leave an empty slot and the tile disappears (verified). Typical case: a tile
clicked on the main page moves into a Tile Bar drop-down menu, which is a separate `TdxTileControl`
([tile-bar.md](tile-bar.md#menu-with-sub-items-in-the-dfm-verified)). Create a copy in the target control, then delete
the original — deferred, because freeing the clicked tile inside its own `OnClick` raises an access violation, and
inside `BeginUpdate`/`EndUpdate`, because a closed popup control has no parent window
(`Control 'tcViewMenu' has no parent window` otherwise). Verified with the Tile Bar sample's names:

# [Delphi](#tab/tabid-delphi)
```delphi
// private: FTileToMove: TdxTileControlItem; procedure MoveTileToMenu;
procedure TForm1.TileToFoodClick(Sender: TdxTileControlItem);
begin
  if FTileToMove <> nil then Exit;           // a move is already pending
  FTileToMove := Sender;
  TThread.ForceQueue(nil, MoveTileToMenu);   // System.Classes; runs after OnClick returns
end;

procedure TForm1.MoveTileToMenu;
var
  ANew: TdxTileControlItem;
begin
  tcViewMenu.BeginUpdate;
  try
    ANew := tcViewMenu.CreateItem(FTileToMove.Size, tcViewMenuGroup1);
    ANew.Text1.Assign(FTileToMove.Text1);    // copy what the tile uses (Text2..4, Glyph, Style, Tag)
    ANew.Glyph.Assign(FTileToMove.Glyph);
    ANew.Style := FTileToMove.Style;
    ANew.OnClick := SubItemClick;
    ANew.Move(tcViewMenuGroup1, 1);          // second place
  finally
    tcViewMenu.EndUpdate;
  end;
  tcTiles.DeleteItem(FTileToMove);           // its form field (tiMail) becomes nil
  FTileToMove := nil;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// private: TdxTileControlItem *FTileToMove; void __fastcall MoveTileToMenu();
void __fastcall TForm1::TileToFoodClick(TdxTileControlItem *Sender)
{
  if (FTileToMove) return;                     // a move is already pending
  FTileToMove = Sender;
  TThread::ForceQueue(NULL, &MoveTileToMenu);  // runs after OnClick returns
}

void __fastcall TForm1::MoveTileToMenu()
{
  tcViewMenu->BeginUpdate();
  try {
    TdxTileControlItem *ANew = tcViewMenu->CreateItem(FTileToMove->Size, tcViewMenuGroup1);
    ANew->Text1->Assign(FTileToMove->Text1);
    ANew->Glyph->Assign(FTileToMove->Glyph);
    ANew->Style = FTileToMove->Style;
    ANew->OnClick = SubItemClick;
    ANew->Move(tcViewMenuGroup1, 1);
  }
  __finally {
    tcViewMenu->EndUpdate();
  }
  tcTiles->DeleteItem(FTileToMove);
  FTileToMove = NULL;
}
```

***

Do not copy with `ANew.Assign(FTileToMove)`: it also copies `GroupIndex`/`IndexInGroup` and shares the
source's `DetailOptions` object. Moving within one control needs none of this — `Sender.Move(AGroup, AIndex)` in
`OnClick` is safe.
