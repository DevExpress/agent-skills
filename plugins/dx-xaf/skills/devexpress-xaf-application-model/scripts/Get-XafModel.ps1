<#
.SYNOPSIS
  Prints a node of an XAF application's Application Model: the generated layer (no XAFML applied)
  and the merged result (all XAFML applied), plus XAFML content that XAF ignores.

.DESCRIPTION
  Builds the application project, then loads it the way the Model Editor does
  (IDesignTimeApplicationFactory + DesignerModelFactory). A small inspector tool is built against the
  DevExpress version and target framework the application itself uses, so the output matches that
  version. The tool is cached per version and framework in the temp folder.

  Loading the model runs the application's design-time factory and module constructors, as the
  Model Editor does. Needs the .NET SDK; a WinForms application (net*-windows) can be loaded on Windows only.

.PARAMETER Project
  The application project (.csproj) of a Blazor or WinForms XAF application, or its folder.
.PARAMETER Node
  Model path, for example Views/Employee_DetailView/Layout or Views/DemoTask_ListView/Columns.
.PARAMETER Show
  generated, merged or both (default).
.PARAMETER Depth
  How many levels below the node to print (default: all).
.PARAMETER NoBuild
  Use the existing build output of the application.

.EXAMPLE
  ./Get-XafModel.ps1 -Project MySolution.Blazor.Server -Node Views/Employee_DetailView/Layout
#>
param(
    [Parameter(Mandatory)] [string] $Project,
    [string] $Node = '',
    [ValidateSet('generated', 'merged', 'both')] [string] $Show = 'both',
    [int] $Depth = 99,
    [switch] $NoBuild
)
$ErrorActionPreference = 'Stop'

# Inspector tool, built against the application's own DevExpress version and target framework (see below).
$inspectorProject = @'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>$(AppTargetFramework)</TargetFramework>
    <UseWindowsForms Condition="$(AppTargetFramework.Contains('-windows'))">true</UseWindowsForms>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>disable</Nullable>
    <CheckEolTargetFramework>false</CheckEolTargetFramework>
    <SatelliteResourceLanguages>en</SatelliteResourceLanguages>
    <NoWarn>$(NoWarn);NU1603;NU1608</NoWarn>
  </PropertyGroup>
  <ItemGroup>
    <FrameworkReference Include="Microsoft.AspNetCore.App" />
    <PackageReference Include="DevExpress.ExpressApp" Version="$(DxVersion)" />
  </ItemGroup>
</Project>
'@

$inspectorSource = @'
// Prints a node of a built XAF application's Application Model, the way the Model Editor builds it
// (IDesignTimeApplicationFactory + DesignerModelFactory): the generated layer (no XAFML applied) and the
// merged result (all module and application XAFML applied), plus any XAFML content XAF could not use.
// Usage: ModelInspector --app-dir <bin dir> --assembly <App.dll> [--node Views/Employee_DetailView/Layout]
//                       [--show generated|merged|both] [--depth N]
using System.Reflection;
using System.Runtime.Loader;
using System.Security;
using System.Text;
using System.Text.RegularExpressions;
using DevExpress.ExpressApp;
using DevExpress.ExpressApp.Design;
using DevExpress.ExpressApp.Model;
using DevExpress.ExpressApp.Model.Core;
using DevExpress.ExpressApp.Utils;

static string Arg(string[] a, string name, string fallback = null) {
    int i = Array.IndexOf(a, name);
    return i >= 0 && i + 1 < a.Length ? a[i + 1] : fallback;
}

string appDir = Path.GetFullPath(Arg(args, "--app-dir"));
string assemblyFile = Arg(args, "--assembly");
string nodePath = Arg(args, "--node", "");
string show = Arg(args, "--show", "both");
int depth = int.Parse(Arg(args, "--depth", "99"));

AssemblyLoadContext.Default.Resolving += (ctx, name) => {
    string p = Path.Combine(appDir, name.Name + ".dll");
    return File.Exists(p) ? ctx.LoadFromAssemblyPath(p) : null;
};
Directory.SetCurrentDirectory(appDir);

IModelApplication model;
try {
    Assembly asm = AssemblyLoadContext.Default.LoadFromAssemblyPath(Path.Combine(appDir, assemblyFile));
    Type factoryType = asm.GetTypes().FirstOrDefault(t => !t.IsAbstract && typeof(IDesignTimeApplicationFactory).IsAssignableFrom(t));
    if(factoryType == null) {
        Console.WriteLine($"ERROR: {assemblyFile} has no IDesignTimeApplicationFactory implementation (the Model Editor needs one too).");
        return 2;
    }
    var factory = (IDesignTimeApplicationFactory)Activator.CreateInstance(factoryType, true);
    XafApplication application = factory.Create();
    var designer = new DesignerModelFactory();
    ApplicationModulesManager modules = designer.CreateModulesManager(application, null, appDir, null);
    FileModelStore store = designer.CreateApplicationModelStore(appDir);
    model = designer.CreateApplicationModel(application, modules, null, store);
}
catch(Exception e) {
    Console.WriteLine($"ERROR: the application model cannot be built: {e.GetType().Name}: {e.Message}");
    for(var inner = e.InnerException; inner != null; inner = inner.InnerException) Console.WriteLine($"  inner: {inner.GetType().Name}: {inner.Message}");
    return 2;
}

var flags = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;
IModelNode merged = model;
foreach(string segment in nodePath.Split('/', StringSplitOptions.RemoveEmptyEntries)) {
    merged = merged?.GetNode(segment);
}
string dxVersion = typeof(ModelNode).Assembly.GetName().Version.ToString(3);
Console.WriteLine($"<!-- DevExpress {dxVersion}; application {assemblyFile} -->");
if(merged == null) {
    Console.WriteLine($"<!-- Node '{nodePath}' not found in the merged model. Check the Id (for example, Views/Employee_DetailView). -->");
}
else {
    // The application root is layered ("Unchanged Master Part" = generator layer + module XAFML, then the
    // application's own XAFML); the innermost first layer is the generator layer. Walk the same path in each.
    var leafLayers = Layer.Leaves((ModelNode)model).ToList();
    ModelNode generated = leafLayers.FirstOrDefault();
    var diffs = leafLayers.Skip(1).ToList();
    foreach(string segment in nodePath.Split('/', StringSplitOptions.RemoveEmptyEntries)) {
        generated = generated == null ? null : Layer.Child(generated, segment);
        diffs = diffs.Select(d => d == null ? null : Layer.Child(d, segment)).ToList();
    }
    // XAF builds a Detail View's generated layout from the layout nodes that XAFML already defines, so once the
    // application's XAFML customizes a layout, the generator layer is no longer the default layout.
    var ownLayer = leafLayers.Skip(1).Select(l => !Regex.IsMatch(l.Id ?? "", @"assembly 'DevExpress\.")).ToList();
    bool layoutCustomized = Regex.IsMatch(nodePath, @"(^|/)Layout(/|$)")
        && diffs.Where((d, i) => d != null && ownLayer[i] && Layer.Children(d).Count > 0).Any();
    if(show is "generated" or "both") {
        Console.WriteLine($"<!-- GENERATED: {nodePath}, before any XAFML is applied. Use these Ids and paths in differences. Values that XAFML changes are left out here; see MERGED. -->");
        if(layoutCustomized) Console.WriteLine("<!-- Not shown: the application's XAFML already customizes this layout, and XAF then builds the generated layout from that customization. Use the Ids and paths in MERGED; to change a group or item, write a difference at its MERGED path. -->");
        else if(generated != null) Console.WriteLine(Writer.WriteGenerated(generated, (ModelNode)merged, diffs, depth));
        else Console.WriteLine("<!-- This node is not generated: it is added by XAFML (IsNewNode). -->");
    }
    if(show is "merged" or "both") {
        Console.WriteLine($"<!-- MERGED: {nodePath}, with all module and application XAFML applied (what the user sees). Attributes set by XAFML are always listed. -->");
        Console.WriteLine(Writer.WriteMerged((ModelNode)merged, diffs, depth));
        foreach(string dup in Writer.DuplicateLayoutItems(merged)) Console.WriteLine($"<!-- WARNING: {dup} -->");
    }
}

// Content XAF could not map to a node or attribute is moved to the unusable model and ignored.
var app = (ModelApplicationBase)model;
// Each XAFML layer keeps what it could not apply in its own UnusableModel. DevExpress's own module layers
// carry platform-specific content that is unusable on the other platform; that is normal and not reported.
var unusableProp = typeof(ModelApplicationBase).GetProperty("UnusableModel", flags);
var found = new List<string>();
foreach(var leaf in Layer.Leaves(app).Skip(1)) {
    if(Regex.IsMatch(leaf.Id ?? "", @"assembly 'DevExpress\.")) continue;
    if(unusableProp?.GetValue(leaf) is not ModelApplicationBase um) continue;
    string xml = new ModelXmlWriter().WriteToString(um, 0);
    if(xml != null && Regex.IsMatch(xml, @"<Application[^>]*>\s*<|<Application\s+\w+=")) found.Add($"<!-- in: {leaf.Id} -->\n{xml.Trim()}");
}
// Unknown attribute names never reach the unusable model: XAF drops them silently. Check every attribute of
// the application's own XAFML (its modules' embedded Model.DesignedDiffs.xafml and the app's Model.xafml).
foreach(var (source, xml) in Xafml.OwnFiles(appDir)) {
    var problems = new List<string>();
    try { Xafml.CheckAttributes((ModelNode)model, System.Xml.Linq.XDocument.Parse(xml).Root, "", problems); }
    catch(System.Xml.XmlException e) { problems.Add($"  the file is not well-formed XML: {e.Message}"); }
            catch(Exception e) { problems.Add($"  cannot check: {e.GetType().Name}: {e.Message}"); }
    if(problems.Count > 0) found.Add($"<!-- in: {source} (attributes XAF does not know, which it ignores, and new nodes without a required value) -->\n" + string.Join("\n", problems));
}
if(found.Count > 0) {
    Console.WriteLine("<!-- UNUSABLE: XAF ignores or rejects this XAFML content (unknown element or attribute names, a missing module, or a new node without a required value): -->");
    foreach(string f in found) Console.WriteLine(f);
}
else {
    Console.WriteLine(unusableProp == null ? "<!-- UNUSABLE: could not be checked in this DevExpress version -->" : "<!-- UNUSABLE: none -->");
}
return 0;

static class Xafml {
    // XAFML attributes that are not model values.
    static readonly HashSet<string> Service = new(StringComparer.OrdinalIgnoreCase) { "IsNewNode", "Removed", "xmlns", "IsRemovedNode" };

    public static IEnumerable<(string source, string xml)> OwnFiles(string appDir) {
        foreach(var dll in Directory.GetFiles(appDir, "*.dll").Where(f => !Path.GetFileName(f).StartsWith("DevExpress.", StringComparison.OrdinalIgnoreCase)
            && !Path.GetFileName(f).StartsWith("Microsoft.", StringComparison.OrdinalIgnoreCase) && !Path.GetFileName(f).StartsWith("System.", StringComparison.OrdinalIgnoreCase))) {
            Assembly asm;
            try { asm = AssemblyLoadContext.Default.Assemblies.FirstOrDefault(a => string.Equals(a.Location, dll, StringComparison.OrdinalIgnoreCase)); }
            catch { continue; }
            if(asm == null) continue; // not part of the application's modules
            foreach(string res in asm.GetManifestResourceNames().Where(r => r.EndsWith(".xafml", StringComparison.OrdinalIgnoreCase))) {
                using var s = asm.GetManifestResourceStream(res);
                using var r = new StreamReader(s);
                yield return ($"{asm.GetName().Name}: {res}", r.ReadToEnd());
            }
        }
        foreach(var file in Directory.GetFiles(appDir, "*.xafml")) yield return (Path.GetFileName(file), File.ReadAllText(file));
    }

    public static void CheckAttributes(ModelNode node, System.Xml.Linq.XElement element, string path, List<string> problems) {
        foreach(var attr in element.Attributes()) {
            string name = attr.Name.LocalName;
            if(Service.Contains(name) || attr.IsNamespaceDeclaration || name == node.KeyValueName) continue;
            string valueName = node.NodeInfo.GetValueNameByXmlName(name) ?? name;
            string where = path == "" ? "Application" : path;
            if(node.GetValueInfo(valueName) == null) {
                problems.Add($"  {where}: {name}=\"{attr.Value}\" (no such attribute on <{element.Name.LocalName}>)");
            }
            else {
                // A property whose XAFML name differs (ModelClass -> ClassName, View -> ViewID) is ignored under its property name.
                string xmlName = node.NodeInfo.GetXmlNameByValueName(valueName);
                if(!string.IsNullOrEmpty(xmlName) && xmlName != name) problems.Add($"  {where}: {name}=\"{attr.Value}\" (the XAFML name is {xmlName})");
            }
        }
        // A node the XAFML adds must set every value XAF marks as required (the Model Editor reports these as errors).
        if(string.Equals(element.Attribute("IsNewNode")?.Value, "True", StringComparison.OrdinalIgnoreCase)) {
            foreach(string missing in MissingRequired(node)) {
                string xmlName = node.NodeInfo.GetXmlNameByValueName(missing);
                problems.Add($"  {(path == "" ? "Application" : path)}: <{element.Name.LocalName}> has no {(string.IsNullOrEmpty(xmlName) ? missing : xmlName)} (a required value)");
            }
        }
        foreach(var childElement in element.Elements()) {
            string key = childElement.Attribute("Id")?.Value ?? childElement.Attribute("Name")?.Value ?? childElement.Attribute("PropertyName")?.Value;
            ModelNode child = null;
            try { child = ((IModelNode)node).GetNode(key ?? childElement.Name.LocalName) as ModelNode; } catch { }
            if(child == null && key != null) { try { child = ((IModelNode)node).GetNode(childElement.Name.LocalName) as ModelNode; } catch { } }
            if(child == null) continue; // removed, or an unknown element (reported as unusable)
            CheckAttributes(child, childElement, (path == "" ? "" : path + "/") + (key ?? childElement.Name.LocalName), problems);
        }
    }

    // Model properties marked [DevExpress.ExpressApp.Model.Required] that have no value in the merged model.
    static IEnumerable<string> MissingRequired(ModelNode node) {
        var names = node.GetType().GetInterfaces().SelectMany(i => i.GetProperties())
            .Where(p => p.GetCustomAttributes(true).Any(a => a.GetType().FullName == "DevExpress.ExpressApp.Model.RequiredAttribute"))
            .Select(p => p.Name).Distinct();
        foreach(string name in names) {
            object value;
            try { value = node.GetValue<object>(name); } catch { continue; }
            if(value == null || (value is string s && s.Trim().Length == 0)) yield return name;
        }
    }
}

// Reads one layer only (no values or children from other layers). These members are not public API.
static class Layer {
    const BindingFlags F = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;
    static readonly MethodInfo ByName = typeof(ModelNode).GetMethod("GetNodeInThisLayer", F, new[] { typeof(string) });
    static readonly MethodInfo ByIndex = typeof(ModelNode).GetMethod("GetNodeInThisLayer", F, new[] { typeof(int) });
    static readonly PropertyInfo Count = typeof(ModelNode).GetProperty("NodeCountInThisLayer", F);
    static readonly MethodInfo HasValue = typeof(ModelNode).GetMethod("HasValueInThisLayer", F, new[] { typeof(string) });
    static readonly MethodInfo GetValue = typeof(ModelNode).GetMethod("GetValueInThisLayer", F)?.MakeGenericMethod(typeof(object));

    static readonly PropertyInfo Layers = typeof(ModelNode).GetProperty("Layers", F);

    // Layers in order, innermost first: the generator layer, then each XAFML difference (modules, application).
    public static IEnumerable<ModelNode> Leaves(ModelNode n) {
        var sub = (Layers?.GetValue(n) as System.Collections.IEnumerable)?.Cast<ModelNode>().ToList();
        if(sub == null || sub.Count == 0) { yield return n; yield break; }
        foreach(var l in sub) foreach(var leaf in Leaves(l)) yield return leaf;
    }

    public static ModelNode Child(ModelNode n, string id) => ByName?.Invoke(n, new object[] { id }) as ModelNode;
    public static ModelNode MergedChild(ModelNode n, string id) => ((IModelNode)n).GetNode(id) as ModelNode;
    public static List<ModelNode> Children(ModelNode n) {
        int count = (int)(Count?.GetValue(n) ?? 0);
        return Enumerable.Range(0, count).Select(i => ByIndex?.Invoke(n, new object[] { i }) as ModelNode).Where(c => c != null).ToList();
    }
    public static bool Has(ModelNode n, string name) => (bool)(HasValue?.Invoke(n, new object[] { name }) ?? false);
    public static object Value(ModelNode n, string name) => GetValue?.Invoke(n, new object[] { name });
}

static class Writer {
    // Attributes worth showing, by model property name; the XML name is looked up per node.
    static readonly string[] Names = {
        "Index", "Caption", "ShowCaption", "ViewItem", "PropertyName", "ModelClass", "View", "Value", "DetailView", "Direction",
        "RelativeSize", "SortIndex", "SortOrder", "GroupIndex", "Criteria", "AllowEdit", "InlineEditMode",
        "MasterDetailMode", "DataSourceCriteria", "TargetType", "TargetPropertyName", "TargetContextIDs",
        "TargetItems", "Context", "AppearanceItemType", "DisplayFormat", "EditMask", "ImageName", "Removed"
    };

    // A view item placed twice in a layout usually means it was moved without removing the generated item.
    public static IEnumerable<string> DuplicateLayoutItems(IModelNode node) {
        var items = new List<(string viewItem, string path)>();
        void Walk(IModelNode n, string path) {
            for(int i = 0; i < n.NodeCount; i++) {
                var c = n.GetNode(i);
                string p = path + "/" + c.GetValue<string>("Id");
                if(c is IModelLayoutViewItem li && li.ViewItem != null) items.Add((li.ViewItem.Id, p));
                Walk(c, p);
            }
        }
        Walk(node, "");
        return items.GroupBy(i => i.viewItem).Where(g => g.Count() > 1)
            .Select(g => $"view item '{g.Key}' is placed {g.Count()} times: {string.Join(", ", g.Select(i => i.path.TrimStart('/')))}");
    }

    static readonly Dictionary<string, string> Defaults = new() {
        ["Removed"] = "False", ["RelativeSize"] = "0", ["SortIndex"] = "-1", ["SortOrder"] = "None", ["GroupIndex"] = "-1"
    };

    // A node to print. Generated mode: "Node" is the generator-layer node and "Merged" the same node in the merged
    // model. Merged mode: "Node" is the merged node. "Diffs" holds the same node in each XAFML layer (null where
    // that layer does not have it).
    record Item(ModelNode Node, ModelNode Merged, List<ModelNode> Diffs, bool Generated);

    public static string WriteMerged(ModelNode merged, List<ModelNode> diffs, int depth) {
        var sb = new StringBuilder();
        WriteNode(new Item(merged, merged, diffs, false), "", depth, sb);
        return sb.ToString().TrimEnd();
    }

    public static string WriteGenerated(ModelNode generated, ModelNode merged, List<ModelNode> diffs, int depth) {
        var sb = new StringBuilder();
        WriteNode(new Item(generated, merged, diffs, true), "", depth, sb);
        return sb.ToString().TrimEnd();
    }

    static string Format(object v) => v switch {
        null => null,
        Type t => t.FullName,
        DevExpress.ExpressApp.DC.ITypeInfo ti => ti.FullName,
        IModelClass c => c.Name,
        IModelNode n => n.GetValue<string>("Id"),
        _ => Convert.ToString(v, System.Globalization.CultureInfo.InvariantCulture)
    };

    static readonly PropertyInfo ValuesInfo = typeof(ModelNodeInfo).GetProperty("ValuesInfo", BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic);

    // The curated names plus every attribute that some XAFML layer sets on this node.
    static IEnumerable<string> NamesFor(Item item) {
        var all = (ValuesInfo?.GetValue(item.Node.NodeInfo) as IEnumerable<ModelValueInfo>)?.Select(v => v.Name) ?? Enumerable.Empty<string>();
        var set = all.Where(n => item.Diffs.Any(d => d != null && Layer.Has(d, n)));
        return Names.Concat(set.Except(Names).OrderBy(n => n));
    }

    static string Value(Item item, string name) {
        try {
            var info = item.Node.GetValueInfo(name);
            if(info == null || info.IsReadOnly) return null;
            if(!item.Generated) return Format(item.Node.GetValue<object>(name));
            // Generated mode: a value the generator stored, or else the computed value, unless XAFML changed it.
            if(Layer.Has(item.Node, name)) return Format(Layer.Value(item.Node, name));
            if(item.Merged == null || item.Diffs.Any(d => d != null && Layer.Has(d, name))) return null;
            return Format(item.Merged.GetValue<object>(name));
        }
        catch { return null; }
    }

    static List<string> Attributes(Item item) {
        ModelNode node = item.Node;
        string element = node.GetXmlName();
        var attrs = new List<string>();
        string key = node.KeyValueName;
        if(!string.IsNullOrEmpty(key) && !string.IsNullOrEmpty(node.Id) && node.Id != element) {
            attrs.Add($"{node.NodeInfo.GetXmlNameByValueName(key) ?? key}=\"{SecurityElement.Escape(node.Id)}\"");
        }
        bool container = node.Id == element;
        foreach(string name in NamesFor(item)) {
            if(name == key || name == "Id" || (container && name == "Index")) continue;
            string v = Value(item, name);
            if(string.IsNullOrEmpty(v) || (Defaults.TryGetValue(name, out var d) && d == v)) continue;
            string xmlName = node.NodeInfo.GetXmlNameByValueName(name) ?? name;
            attrs.Add($"{xmlName}=\"{SecurityElement.Escape(v)}\"");
        }
        return attrs;
    }

    static void WriteNode(Item item, string indent, int depth, StringBuilder sb) {
        ModelNode node = item.Node;
        string element = node.GetXmlName();
        var attrs = Attributes(item);
        var children = new List<Item>();
        var childNodes = item.Generated ? Layer.Children(node)
            : Enumerable.Range(0, node.NodeCount).Select(i => (ModelNode)((IModelNode)node).GetNode(i)).ToList();
        foreach(var c in childNodes) {
            var merged = item.Generated ? (item.Merged == null ? null : Layer.MergedChild(item.Merged, c.Id)) : c;
            children.Add(new Item(c, merged, item.Diffs.Select(d => d == null ? null : Layer.Child(d, c.Id)).ToList(), item.Generated));
        }
        // Skip empty single-child nodes (for example, a column's <Summary>): they carry nothing to edit.
        children.RemoveAll(c => c.Node.Id == c.Node.GetXmlName() && c.Node.NodeCount == 0 && Layer.Children(c.Node).Count == 0
            && Attributes(c).Count == 0);
        sb.Append(indent).Append('<').Append(element);
        foreach(string a in attrs) sb.Append(' ').Append(a);
        if(children.Count == 0 || depth <= 0) {
            sb.AppendLine(children.Count == 0 ? " />" : $" /> <!-- {children.Count} child node(s), use a deeper path or --depth -->");
            return;
        }
        sb.AppendLine(">");
        foreach(var c in children) WriteNode(c, indent + "  ", depth - 1, sb);
        sb.Append(indent).Append("</").Append(element).AppendLine(">");
    }
}
'@

if (Test-Path $Project -PathType Container) {
    $found = @(Get-ChildItem $Project -Filter *.csproj -File)
    if ($found.Count -ne 1) { throw "Expected one .csproj in '$Project', found $($found.Count). Pass the .csproj path." }
    $Project = $found[0].FullName
}
$Project = (Resolve-Path $Project).Path

if (-not $NoBuild) {
    $out = dotnet build $Project -nologo -v q -clp:NoSummary 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { Write-Output "ERROR: the application does not build. Fix the build first:`n$out"; exit 1 }
}

# Several frameworks are possible; take the first one the project builds for.
$tfm = (dotnet msbuild $Project -getProperty:TargetFramework).Trim()
if (-not $tfm) { $tfm = ((dotnet msbuild $Project -getProperty:TargetFrameworks).Trim() -split ';')[0] }
$targetPath = (dotnet msbuild $Project -getProperty:TargetPath "-p:TargetFramework=$tfm").Trim()
$appDir = Split-Path $targetPath
if (-not (Test-Path $targetPath)) { Write-Output "ERROR: build output not found: $targetPath"; exit 1 }
$onWindows = ($PSVersionTable.PSEdition -ne 'Core') -or $IsWindows
if ($tfm -match '-windows' -and -not $onWindows) {
    Write-Output "ERROR: $tfm applications can be loaded on Windows only. Inspect the Blazor application instead."; exit 1
}

# The DevExpress version the application really uses: the version of its DevExpress.ExpressApp assembly.
$dxDll = Get-ChildItem $appDir -Filter 'DevExpress.ExpressApp.v*.dll' -File |
    Where-Object Name -match '^DevExpress\.ExpressApp\.v\d+\.\d+\.dll$' | Select-Object -First 1
if (-not $dxDll) { Write-Output "ERROR: no DevExpress.ExpressApp assembly in $appDir. Is this an XAF application project?"; exit 1 }
$dxVersion = ([Version]$dxDll.VersionInfo.FileVersion).ToString(3)
# The NuGet package version can carry a suffix the assembly does not have (26.2.2-beta): take it from the app's deps.json.
$deps = Get-ChildItem $appDir -Filter '*.deps.json' -File | Select-Object -First 1
if ($deps -and (Get-Content $deps.FullName -Raw) -match '"DevExpress\.ExpressApp/([^"]+)"') { $dxVersion = $Matches[1] }

# The inspector's source is embedded below and written to the temp folder only, so the skill folder
# holds no C# project that a build, a search or a code analyzer could pick up.
$toolDir = Join-Path ([IO.Path]::GetTempPath()) "xaf-model-inspector/$dxVersion-$tfm"
$exeName = if ($onWindows) { 'ModelInspector.exe' } else { 'ModelInspector' }
$exe = Join-Path $toolDir "bin/$exeName"
$hashFile = Join-Path $toolDir 'source.sha256'
$sha = [Security.Cryptography.SHA256]::Create()
$sourceHash = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($inspectorProject + $inspectorSource))) -replace '-', ''
# One build at a time per machine: parallel calls share the cached tool.
$mutex = New-Object System.Threading.Mutex($false, 'xaf-model-inspector-build')
[void]$mutex.WaitOne()
try {
    $stale = -not (Test-Path $exe) -or -not (Test-Path $hashFile) -or ((Get-Content $hashFile -Raw).Trim() -ne $sourceHash)
    if ($stale) {
        New-Item -ItemType Directory -Force $toolDir | Out-Null
        Get-ChildItem $toolDir -File | Remove-Item -Force
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        [IO.File]::WriteAllText((Join-Path $toolDir 'ModelInspector.csproj'), $inspectorProject, $utf8)
        [IO.File]::WriteAllText((Join-Path $toolDir 'Program.cs'), $inspectorSource, $utf8)
        # Packages come from the local NuGet cache, where the application's own build put them. Otherwise restore
        # uses the configured sources plus nuget.org, and skips a source it cannot reach (for example, a missing local DevExpress feed).
        $out = dotnet build (Join-Path $toolDir 'ModelInspector.csproj') -nologo -v q -clp:NoSummary -o (Join-Path $toolDir 'bin') "-p:AppTargetFramework=$tfm" "-p:DxVersion=$dxVersion" "-p:RestoreAdditionalProjectSources=https://api.nuget.org/v3/index.json" "-p:RestoreIgnoreFailedSources=true" 2>&1 | Out-String
        if ($LASTEXITCODE -ne 0) { Write-Output "ERROR: the model inspector does not build for DevExpress $dxVersion / $tfm`n$out"; exit 1 }
        [IO.File]::WriteAllText($hashFile, $sourceHash)
    }
}
finally { $mutex.ReleaseMutex() }

# Windows PowerShell 5.1 drops an empty-string argument to a native program, so pass --node only when a node is given
# (the inspector prints the root without it).
$inspectorArgs = @('--app-dir', $appDir, '--assembly', (Split-Path $targetPath -Leaf))
if ($Node) { $inspectorArgs += @('--node', $Node) }
$inspectorArgs += @('--show', $Show, '--depth', $Depth)
& $exe @inspectorArgs
$code = $LASTEXITCODE
$schemaVersion = '26.2'
if (-not $dxVersion.StartsWith("$schemaVersion.")) {
    Write-Output "<!-- NOTE: this application uses DevExpress $dxVersion; the skill's schema files describe $schemaVersion. Trust the element and attribute names printed above, and check others in the documentation. -->"
}
exit $code
