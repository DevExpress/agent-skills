# Server Mode

For large datasets (roughly 50,000+ records): the first page displays immediately, further records
load in small sets while scrolling, and sorting, grouping, filtering, and summaries run on the
database server. A `TdxServerModeDataController` (unit `dxServerModeData`) reads data through a
server-mode data source component that uses a `TCustomConnection` descendant. Only ExpressQuantumGrid
supports server mode: use a `TcxGridServerModeTableView` (unit `cxGridServerModeTableView`) or
Server Mode Banded Table View instead of a DB View. Server Mode Views do not support master-detail.

**Supported databases**: Microsoft SQL Server, Microsoft Access, MySQL, Firebird, InterBase, Oracle,
Advantage, PostgreSQL, SQLite. InterBase supports table-based data sources only.

## When You Need This

- FireDAC/dbExpress/ADO server-mode data sources
- Supported databases

## Data Source Components

| Connection (`Connection` property) | Table-based (`TableName`: table or view) | Query-based (`SQL`) | Unit |
|---|---|---|---|
| FireDAC `TFDConnection` | `TdxServerModeFireDACDataSource` | `TdxServerModeFireDACQueryDataSource` | `dxServerModeFireDACDataSource` |
| dbExpress `TSQLConnection` | `TdxServerModeDBXDataSource` | `TdxServerModeDBXQueryDataSource` | `dxServerModeDBXDataSource` |
| ADO `TADOConnection` | `TdxServerModeADODataSource` | `TdxServerModeADOQueryDataSource` | `dxServerModeADODataSource` |

Common members (`TdxServerModeCustomDataSource`): `Connection`, `SQLAdapter`/`SQLAdapterClass`/`SQLAdapterClassName`,
`KeyFieldNames`, `Active` (default `False`), `Fields`, `Open`/`Close`/`Refresh`, `BeforeOpen`/`AfterOpen`.
Table-based: `TableName`, `ReadOnly` (default `False`), `PopulateTableNames`. Query-based: `SQL: TStrings`.
FireDAC/dbExpress sources: `Options.SchemaName` (SQL Server schema; default schema if empty).

**Before `Active := True`** (otherwise an error is raised): connect the connection component
(`Connected := True`), then set `Connection`, the SQL adapter, `TableName` or `SQL`, and
`KeyFieldNames` (at least one key field; `;`-separated). Table-based sources default
`KeyFieldNames` to the table's primary key.

| Database | `SQLAdapterClassName` |
|---|---|
| SQL Server | `'TdxServerModeMSSQLAdapter'` |
| Access | `'TdxServerModeMSAccessAdapter'` |
| MySQL | `'TdxServerModeMySQLAdapter'` |
| Firebird | `'TdxServerModeFirebirdAdapter'` |
| InterBase | `'TdxServerModeInterBaseAdapter'` |
| Oracle | `'TdxServerModeOracleAdapter'` |
| Advantage | `'TdxServerModeAdvantageAdapter'` |
| PostgreSQL | `'TdxServerModePostgreSQLAdapter'` |
| SQLite | `'TdxServerModeSQLiteAdapter'` |

## Create, Configure, and Link a Data Source

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxServerModeData, dxServerModeFireDACDataSource;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FDConnection1.Connected := True;
  ServerModeSource := TdxServerModeFireDACDataSource.Create(Self);
  ServerModeSource.Connection := FDConnection1;
  ServerModeSource.SQLAdapterClassName := 'TdxServerModeMSSQLAdapter';
  ServerModeSource.TableName := 'Orders';
  ServerModeSource.KeyFieldNames := 'OrderNo';
  ServerModeSource.Active := True;
  // Query-based instead: TdxServerModeFireDACQueryDataSource + SQL.Text := 'SELECT ...'
  cxGrid1ServerModeTableView1.DataController.DataSource := ServerModeSource;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxServerModeData.hpp"
#include "dxServerModeFireDACDataSource.hpp"
#pragma link "dxServerModeFireDACDataSource"

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  FDConnection1->Connected = true;
  ServerModeSource = new TdxServerModeFireDACDataSource(this);
  ServerModeSource->Connection = FDConnection1;
  ServerModeSource->SQLAdapterClassName = "TdxServerModeMSSQLAdapter";
  ServerModeSource->TableName = "Orders";
  ServerModeSource->KeyFieldNames = "OrderNo";
  ServerModeSource->Active = true;
  // Query-based instead: TdxServerModeFireDACQueryDataSource + SQL->Text = "SELECT ..."
  cxGrid1ServerModeTableView1->DataController->DataSource = ServerModeSource;
}
```

***

In the `.dfm`: the connection and the data source are component blocks on the form; the source's adapter,
`TableName`, and `KeyFieldNames` are published, and the View's `DataController.DataSource` names the source.
Open the source (`Active`) in code ([mode table](design-time-dfm.md)).

## Troubleshooting

- **Error on activation**: missing `Connection`, SQL adapter, `TableName`/`SQL`, or key field.
- **Query-based source fails on InterBase**: use a table-based source.
- **Slow grouping/filtering**: shaping runs on the server — index the filtered/grouped columns.
