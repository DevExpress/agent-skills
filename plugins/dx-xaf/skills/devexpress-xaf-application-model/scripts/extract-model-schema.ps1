<#
.SYNOPSIS
  Writes the Application Model schema of an XAF application as compact Markdown files (the format of
  the skill's references/schema files): every node, attribute, type, default and the module that adds it.

.DESCRIPTION
  Builds one or two XAF application projects (-Project: a Blazor and/or a WinForms application),
  loads each one the way the Model Editor does (IDesignTimeApplicationFactory + DesignerModelFactory),
  and dumps the C# source of its generated model classes, the code XAF generates for ModelApplication,
  ModelListView, ModelColumn, ... Each generated class contains an InitializeNodeInfo method that lists:
    AddValueInfo      -> node attributes (name, type, localizable, read-only, data source, converter)
    AddXmlName        -> the XAFML attribute name when it differs from the property name
    AddDefaultValue   -> constant default, or a method that computes the default
    AddChildInfo      -> single child nodes (always exist)
    AddListChildInfo  -> list item element names
  and ModelApplicationCreatorInfo lists the key attribute and the nodes generator for every node.
  The dump also names the interface that declares every property and the assembly of every interface;
  each attribute and node is labeled with the module (assembly) that adds it.

  The output covers exactly the modules the applications use, their own modules and model extenders
  included. With a Blazor and a WinForms application, it marks every node and attribute that exists on
  one platform only, and shows both defaults where the platforms differ.

  The dump tool is built against the DevExpress version and target framework of the application, and
  cached in the temp folder. Loading the model runs the application's design-time factory and module
  constructors, as the Model Editor does. Needs the .NET SDK; a WinForms application can be loaded on
  Windows only. Works on Windows PowerShell 5.1 and PowerShell 7.

.PARAMETER Project
  One or two application projects (.csproj or its folder): a Blazor application, a WinForms
  application, or one of each, separated by a comma.
.PARAMETER NoBuild
  Use the existing build output of the applications.
.PARAMETER DumpDir
  Keep the dumps in this folder (GeneratedApplicationModel.Blazor.cs, GeneratedApplicationModel.Win.cs).
.PARAMETER InputPath
  Instead of -Project: a Blazor application dump saved earlier with -DumpDir.
.PARAMETER WinInputPath
  With -InputPath: a WinForms application dump saved earlier with -DumpDir.

.EXAMPLE
  ./extract-model-schema.ps1 -Project MySolution.Blazor.Server, MySolution.Win -OutDir model-schema
#>
[CmdletBinding(DefaultParameterSetName = 'Project')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'Project')][string[]]$Project,
    [Parameter(ParameterSetName = 'Project')][switch]$NoBuild,
    [Parameter(ParameterSetName = 'Project')][string]$DumpDir,
    [Parameter(Mandatory = $true, ParameterSetName = 'Dump')][string]$InputPath,
    [Parameter(ParameterSetName = 'Dump')][string]$WinInputPath,
    [Parameter(Mandatory = $true)][string]$OutDir,
    # Node classes to leave out: nodes produced by application-specific code (custom rules, etc.), and
    # WinForms nodes that store runtime UI state (Model Editor, toolbar, navigation bar and form states):
    # XAF writes them to the user's differences; nobody writes them by hand.
    [string[]]$ExcludeClasses = @(
        'ModelRuleMemberPermissionsCriteria', 'ModelRuleObjectPermissionsCriteria',
        'ModelEditorControlSettings', 'ModelMRUEditSettings', 'ModelModelEditorSettings',
        'ModelSearchControlSettings', 'ModelSearchControllerSettings',
        'ModelTemplateBar', 'ModelTemplateBarItem', 'ModelTemplateBarItemBase', 'ModelTemplateBarState',
        'ModelTemplateNavBarCustomization', 'ModelTemplateNavBarGroupCustomization',
        'ModelTemplateOfficeNavigationBarCustomization',
        'ModelTemplateXtraBarsCustomization', 'ModelTemplateXtraBarsCustomizations',
        # Stand-alone copies of WinForms layout extenders; their attributes are listed on LayoutGroup/LayoutItem.
        'ModelWinLayoutGroup', 'ModelWinLayoutItem')
)

$ErrorActionPreference = 'Stop'

# ---- Dump tool, built against the application's own DevExpress version and target framework ----------
$dumpToolProject = @'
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

$dumpToolSource = @'
// Writes the C# code XAF generates for the Application Model node classes of a built XAF application, loaded
// the way the Model Editor loads it (IDesignTimeApplicationFactory + DesignerModelFactory), with the hints
// extract-model-schema.ps1 reads: the interface that declares every property, the assembly of every interface,
// and the DevExpress version.
// Usage: ModelDump --app-dir <bin dir> --assembly <App.dll> --output <file>
using System.Reflection;
using System.Runtime.Loader;
using System.Text;
using System.Text.RegularExpressions;
using DevExpress.ExpressApp;
using DevExpress.ExpressApp.Design;
using DevExpress.ExpressApp.Model;
using DevExpress.ExpressApp.Model.Core;
using DevExpress.ExpressApp.Utils;

static string Arg(string[] a, string name) {
    int i = Array.IndexOf(a, name);
    return i >= 0 && i + 1 < a.Length ? a[i + 1] : null;
}

string appDir = Path.GetFullPath(Arg(args, "--app-dir"));
string assemblyFile = Arg(args, "--assembly");
string output = Path.GetFullPath(Arg(args, "--output"));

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

// The generator XAF itself uses for the model classes, with the arguments of this application's model.
var flags = BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public;
ModelApplicationCreator creator = ((ModelNode)model).CreatorInstance;
object properties = typeof(ModelApplicationCreator).GetField("properties", flags).GetValue(creator);
Assembly core = typeof(ModelApplicationCreator).Assembly;
Type argsType = core.GetType("DevExpress.ExpressApp.Model.Core.ModelAssemblyGeneratorArguments", throwOnError: true);
object genArgs = argsType.GetConstructors(flags)[0].Invoke(new[] { properties });
object F(string name) => argsType.GetField(name, flags).GetValue(genArgs);
var generator = (ModelApplicationCodeGenerator)typeof(ModelApplicationCodeGenerator).GetConstructors(flags)
    .Single(c => c.GetParameters().Length == 4)
    .Invoke(new[] { F("customInterfacesToGenerate"), F("classDescriptions"), F("customLogics"), F("interfaceExtenders") });
string source = generator.GenerateCode(out _);

// The interface that declares every property, from the generator's own class info (the PropertyInfo the
// generated code is built from), as a comment line after each class header:
// DXDescriptionAttribute(@"Namespace.IModelX,Property").
Type finderType = core.GetType("DevExpress.ExpressApp.Model.Core.CodeGeneratorLogicClassesFinder", throwOnError: true);
object finder = finderType.GetConstructors(flags).Single(c => c.GetParameters().Length == 1).Invoke(new[] { F("customLogics") });
var declaring = new Dictionary<string, List<string>>();
foreach(ClassDescription cd in (ClassDescription[])F("classDescriptions")) {
    var info = new ModelClassInfo(cd.Name, cd.BaseClass, cd.Interfaces, (ICodeGeneratorLogicClassesFinder)finder, (ModelInterfaceExtenders)F("interfaceExtenders"));
    declaring[cd.Name] = info.Properties.Select(p => $"{p.Property.DeclaringType.FullName},{p.Property.Name}").ToList();
}
var header = new Regex(@"^public class (Model\w+) : (.*) \{$");
var sb = new StringBuilder();
foreach(var line in source.Split('\n')) {
    sb.Append(line).Append('\n');
    var m = header.Match(line.TrimEnd('\r'));
    if(!m.Success || !declaring.TryGetValue(m.Groups[1].Value, out var props)) continue;
    foreach(var p in props) sb.Append($"\t// DXDescriptionAttribute(@\"{p}\")\n");
}
source = sb.ToString();

// The assembly of every interface the code names, as header lines: DXInterfaceAssembly(@"Namespace.IModelX","Assembly").
// "(none)" marks an assembly that is not in the application folder: one XAF generated at run time, or a .NET assembly.
var types = AppDomain.CurrentDomain.GetAssemblies().SelectMany(a => { try { return a.GetTypes(); } catch(ReflectionTypeLoadException e) { return e.Types.Where(t => t != null); } })
    .Where(t => t.IsInterface && t.FullName != null).GroupBy(t => t.FullName).ToDictionary(g => g.Key, g => g.First());
var named = new SortedSet<string>(StringComparer.Ordinal);
foreach(Match im in Regex.Matches(source, @"global::([\w.]+)(?![\w.<])|DXDescriptionAttribute\(@""([\w.]+),"))
    named.Add(im.Groups[1].Success ? im.Groups[1].Value : im.Groups[2].Value);
var head = new StringBuilder();
head.Append($"// DXVersion(@\"{core.GetName().Version.ToString(2)}\")\n");
foreach(var name in named) {
    if(!types.TryGetValue(name, out var iface)) continue;
    Assembly a = iface.Assembly;
    string assemblyName = a.GetName().Name;
    if(a.IsDynamic || !File.Exists(Path.Combine(appDir, assemblyName + ".dll"))) assemblyName = "(none)";
    head.Append($"// DXInterfaceAssembly(@\"{name}\",\"{assemblyName}\")\n");
}
File.WriteAllText(output, head.ToString() + source);
Console.WriteLine($"Wrote {output}");
return 0;
'@

# Builds an application project, then dumps its generated model classes to $OutFile. Returns the platform (Blazor or Win).
function Export-ModelDump([string]$ProjectPath, [string]$OutFile) {
    if (Test-Path $ProjectPath -PathType Container) {
        $found = @(Get-ChildItem $ProjectPath -Filter *.csproj -File)
        if ($found.Count -ne 1) { throw "Expected one .csproj in '$ProjectPath', found $($found.Count). Pass the .csproj path." }
        $ProjectPath = $found[0].FullName
    }
    $ProjectPath = (Resolve-Path $ProjectPath).Path
    if (-not $NoBuild) {
        $out = dotnet build $ProjectPath -nologo -v q -clp:NoSummary 2>&1 | Out-String
        if ($LASTEXITCODE -ne 0) { throw "The application does not build. Fix the build first:`n$out" }
    }
    # Several frameworks are possible; take the first one the project builds for.
    $tfm = (dotnet msbuild $ProjectPath -getProperty:TargetFramework).Trim()
    if (-not $tfm) { $tfm = ((dotnet msbuild $ProjectPath -getProperty:TargetFrameworks).Trim() -split ';')[0] }
    $targetPath = (dotnet msbuild $ProjectPath -getProperty:TargetPath "-p:TargetFramework=$tfm").Trim()
    $appDir = Split-Path $targetPath
    if (-not (Test-Path $targetPath)) { throw "Build output not found: $targetPath" }
    $onWindows = ($PSVersionTable.PSEdition -ne 'Core') -or $IsWindows
    if ($tfm -match '-windows' -and -not $onWindows) { throw "$tfm applications can be loaded on Windows only." }
    $dxDll = Get-ChildItem $appDir -Filter 'DevExpress.ExpressApp.v*.dll' -File |
        Where-Object Name -match '^DevExpress\.ExpressApp\.v\d+\.\d+\.dll$' | Select-Object -First 1
    if (-not $dxDll) { throw "No DevExpress.ExpressApp assembly in $appDir. Is this an XAF application project?" }
    $dxVersion = ([Version]$dxDll.VersionInfo.FileVersion).ToString(3)
    # The NuGet package version can carry a suffix the assembly does not have (26.2.2-beta): take it from the app's deps.json.
    $deps = Get-ChildItem $appDir -Filter '*.deps.json' -File | Select-Object -First 1
    if ($deps -and (Get-Content $deps.FullName -Raw) -match '"DevExpress\.ExpressApp/([^"]+)"') { $dxVersion = $Matches[1] }

    # The tool's source is embedded above and written to the temp folder only, so the skill folder holds
    # no C# project that a build, a search or a code analyzer could pick up.
    $toolDir = Join-Path ([IO.Path]::GetTempPath()) "xaf-model-dump/$dxVersion-$tfm"
    $exe = Join-Path $toolDir "bin/$(if ($onWindows) { 'ModelDump.exe' } else { 'ModelDump' })"
    $hashFile = Join-Path $toolDir 'source.sha256'
    $sha = [Security.Cryptography.SHA256]::Create()
    $sourceHash = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($dumpToolProject + $dumpToolSource))) -replace '-', ''
    $mutex = New-Object System.Threading.Mutex($false, 'xaf-model-dump-build')
    [void]$mutex.WaitOne()
    try {
        $stale = -not (Test-Path $exe) -or -not (Test-Path $hashFile) -or ((Get-Content $hashFile -Raw).Trim() -ne $sourceHash)
        if ($stale) {
            New-Item -ItemType Directory -Force $toolDir | Out-Null
            Get-ChildItem $toolDir -File | Remove-Item -Force
            $utf8 = New-Object System.Text.UTF8Encoding($false)
            [IO.File]::WriteAllText((Join-Path $toolDir 'ModelDump.csproj'), $dumpToolProject, $utf8)
            [IO.File]::WriteAllText((Join-Path $toolDir 'Program.cs'), $dumpToolSource, $utf8)
            # Packages come from the local NuGet cache, where the application's own build put them. Otherwise restore
            # uses the configured sources plus nuget.org, and skips a source it cannot reach (for example, a missing local DevExpress feed).
            $out = dotnet build (Join-Path $toolDir 'ModelDump.csproj') -nologo -v q -clp:NoSummary -o (Join-Path $toolDir 'bin') "-p:AppTargetFramework=$tfm" "-p:DxVersion=$dxVersion" "-p:RestoreAdditionalProjectSources=https://api.nuget.org/v3/index.json" "-p:RestoreIgnoreFailedSources=true" 2>&1 | Out-String
            if ($LASTEXITCODE -ne 0) { throw "The model dump tool does not build for DevExpress $dxVersion / $tfm`n$out" }
            [IO.File]::WriteAllText($hashFile, $sourceHash)
        }
    }
    finally { $mutex.ReleaseMutex() }

    $out = & $exe --app-dir $appDir --assembly (Split-Path $targetPath -Leaf) --output $OutFile 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { throw "The model of $ProjectPath cannot be dumped:`n$out" }
    if ($tfm -match '-windows') { return 'Win' } else { return 'Blazor' }
}

# Dumps to read, by platform.
$dumpPaths = [ordered]@{}
if ($PSCmdlet.ParameterSetName -eq 'Project') {
    # Accept "-Project A, B" and, through pwsh -File, "-Project A,B" (one string).
    $Project = @($Project | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($Project.Count -gt 2) { throw 'Pass one or two application projects: a Blazor and/or a WinForms application.' }
    $dumpFolder = if ($DumpDir) { $DumpDir } else { Join-Path ([IO.Path]::GetTempPath()) "xaf-model-dump/dumps-$PID" }
    New-Item -ItemType Directory -Force $dumpFolder | Out-Null
    $byPlatform = @{}
    foreach ($p in $Project) {
        $file = Join-Path (Resolve-Path $dumpFolder).Path "GeneratedApplicationModel.$($byPlatform.Count).cs"
        $platform = Export-ModelDump $p $file
        if ($byPlatform.ContainsKey($platform)) { throw "Both projects are $platform applications. Pass at most one Blazor and one WinForms application." }
        $final = Join-Path (Split-Path $file) "GeneratedApplicationModel.$platform.cs"
        Move-Item $file $final -Force
        $byPlatform[$platform] = $final
    }
    foreach ($k in 'Blazor', 'Win') { if ($byPlatform.ContainsKey($k)) { $dumpPaths[$k] = $byPlatform[$k] } }
}
else {
    $dumpPaths['Blazor'] = $InputPath
    if ($WinInputPath) { $dumpPaths['Win'] = $WinInputPath }
}

function Short([string]$t) {
    if (-not $t) { return $t }
    $t = $t -replace 'global::', ''
    $t = $t -replace 'System\.Collections\.Generic\.', ''
    $t = [regex]::Replace($t, '([A-Za-z_][A-Za-z0-9_]*\.)+([A-Za-z_][A-Za-z0-9_]*)', '$2')
    return $t
}

# From the dumps' header lines: the assembly of every interface they name, DXInterfaceAssembly(@"Namespace.IModelX","Assembly"),
# and the DevExpress version, DXVersion(@"26.2").
$script:InterfaceAssembly = @{}
$script:DxVersion = $null

# The module that adds an interface, from the interface's assembly: every XAF module ships as its own assembly
# (DevExpress.ExpressApp.Scheduler.Blazor.v<version> -> Scheduler.Blazor). Two assemblies hold more than one part:
# the core assembly (core model, no label; SystemModule) and DevExpress.Persistent.Base (labeled by namespace).
# An interface from the application's own assemblies is labeled with that assembly's name (MySolution.Module).
function ModuleOf([string]$iface) {
    if (-not $iface) { return '' }
    $assembly = $script:InterfaceAssembly[$iface]
    if (-not $assembly) { throw "The dump lists no assembly for $iface. Create the dumps with -Project (and keep them with -DumpDir)." }
    if ($assembly -eq '(none)' -or $assembly -match '^(System|Microsoft|netstandard|mscorlib)(\.|$)') { return '' }
    $assembly = $assembly -replace '\.v\d+\.\d+$', ''
    $namespace = $iface -replace '\.[^.]+$', ''
    switch ($assembly) {
        'DevExpress.ExpressApp' { return $(if ($namespace -eq 'DevExpress.ExpressApp.SystemModule') { 'SystemModule' } else { '' }) }
        # Interfaces that business classes use in attributes, each in its module's namespace
        # (DevExpress.Persistent.Validation, DevExpress.ExpressApp.ConditionalAppearance).
        'DevExpress.Persistent.Base' { return $namespace -replace '^.*\.', '' }
    }
    if ($assembly -notmatch '^DevExpress\.') { return $assembly }
    if ($assembly -notmatch '^DevExpress\.ExpressApp\.(.+)$') { return '' }
    # Keep the module names the schema files use: ViewVariantsModule -> ViewVariants, FileAttachment -> FileAttachments.
    return $Matches[1] -replace '^ViewVariantsModule$', 'ViewVariants' -replace '^FileAttachment\b', 'FileAttachments'
}

# ---- Read one dump into node descriptions ---------------------------------------------------
function Read-Dump([string]$path) {
    $lines = [IO.File]::ReadAllLines((Resolve-Path $path))
    foreach ($l in $lines) {
        if ($l -match '^// DXInterfaceAssembly\(@"([\w.]+)","([^"]+)"\)$') { $script:InterfaceAssembly[$Matches[1]] = $Matches[2] }
        elseif ($l -match '^// DXVersion\(@"([\d.]+)"\)$') { $script:DxVersion = $Matches[1] }
        elseif ($l -match '^\S' -and $l -notmatch '^//') { break }
    }

    # class boundaries
    $classes = [ordered]@{}
    $cur = $null
    for ($i = 0; $i -lt $lines.Length; $i++) {
        $l = $lines[$i]
        if ($l -match '^public class (Model\w+) : (.*) \{$') {
            $cur = [pscustomobject]@{ Name = $Matches[1]; Bases = $Matches[2]; Start = $i; End = $i }
            $classes[$cur.Name] = $cur
        }
        elseif ($l -eq '}' -and $cur) { $cur.End = $i; $cur = $null }
    }

    # creator info: key attribute + generator
    $gen = @{}; $key = @{}; $curGen = ''
    foreach ($l in $lines) {
        if ($l -match 'nodesGenerator = new ([\w.]+)\(') { $curGen = ($Matches[1] -split '\.')[-1] }
        elseif ($l -match 'nodesGenerator = DevExpress\.ExpressApp\.Model\.Core\.ModelNodesDefaultInterfaceGenerator') { $curGen = '' }
        if ($l -match 'AddNodeInfo\((Model\w+)\.Create, .*, nodesGenerator, "(\w*)"\);') {
            $gen[$Matches[1]] = $curGen
            $key[$Matches[1]] = $(if ($Matches[2]) { $Matches[2] } else { 'Id' })
        }
    }

    # element names and parent links. "Item" is a generic list alias that is only the real
    # element name when no other name exists for that child class.
    $listItems = @{}; $single = @{}
    foreach ($cls in $classes.Values) {
        $li = New-Object System.Collections.ArrayList
        $si = New-Object System.Collections.ArrayList
        for ($k = $cls.Start; $k -le $cls.End; $k++) {
            $l = $lines[$k]
            if ($l -match 'nodeInfo\.AddListChildInfo\("(\w+)", typeof\((Model\w+)\)') { [void]$li.Add(@($Matches[1], $Matches[2])) }
            elseif ($l -match 'nodeInfo\.AddChildInfo\("(\w+)", typeof\((Model\w+)\), typeof\(global::([\w.]+)\)') { [void]$si.Add(@($Matches[1], $Matches[2], $Matches[3])) }
        }
        $clean = New-Object System.Collections.ArrayList
        foreach ($p in $li) {
            if ($p[0] -eq 'Item') {
                $other = @($li | Where-Object { $_[1] -eq $p[1] -and $_[0] -ne 'Item' })
                if ($other.Count -gt 0) { continue }
            }
            [void]$clean.Add($p)
        }
        $listItems[$cls.Name] = $clean
        $single[$cls.Name] = $si
    }
    $elemNames = @{}; $parents = @{}
    function AddTo($h, $k, $v) { if (-not $h.ContainsKey($k)) { $h[$k] = New-Object System.Collections.ArrayList }; if (-not $h[$k].Contains($v)) { [void]$h[$k].Add($v) } }
    foreach ($pn in $listItems.Keys) {
        if ($pn -in $ExcludeClasses) { continue }
        foreach ($p in $listItems[$pn]) { AddTo $elemNames $p[1] "<$($p[0])>"; AddTo $parents $p[1] "$pn (list item <$($p[0])>)" }
    }
    foreach ($pn in $single.Keys) {
        if ($pn -in $ExcludeClasses) { continue }
        foreach ($p in $single[$pn]) { AddTo $elemNames $p[1] "<$($p[0])> (single child)"; AddTo $parents $p[1] "$pn (child <$($p[0])>)" }
    }

    function ParseDefaultMethod($cls, [string]$method) {
        for ($k = $cls.Start; $k -le $cls.End; $k++) {
            if ($lines[$k] -match ("^\tglobal::System\.Object " + [regex]::Escape($method) + "\(\) \{")) {
                $vars = @{}
                for ($m = $k + 1; $m -le $cls.End; $m++) {
                    $b = $lines[$m].Trim().Replace('global::', '')
                    if ($b -eq '}') { break }
                    if ($b -match '^return ([\w.]+)\.(Get_\w+)\((this)?\);') {
                        $cn = ($Matches[1] -split '\.')[-1]
                        if ($cn -like 'logic_*') { $cn = 'ModelMemberViewItemDomainLogic' }
                        return "logic $cn.$($Matches[2])"
                    }
                    if ($b -match '^[\w.:<>?, \[\]]+ (i\d+) = (.+);$') {
                        $v = $Matches[1]; $e = $Matches[2]
                        if ($e -match '^\((i\d+)\) as ') { $vars[$v] = $vars[$Matches[1]] }
                        elseif ($e -match '^(i\d+) != null \? \1\.(\w+) : ') { $vars[$v] = "$($vars[$Matches[1]]).$($Matches[2])" }
                        elseif ($e -match '^(\w+)$') { $vars[$v] = $Matches[1] }
                        else { $vars[$v] = "<$e>" }
                        continue
                    }
                    if ($b -match '^return (i\d+) != null \? \1\.(\w+) : ') { return "= $($vars[$Matches[1]]).$($Matches[2])" }
                    if ($b -match '^return this != null \? this\.(\w+) : ') { return "= this.$($Matches[1])" }
                    if ($b -match '^return (.+);$') {
                        $c = Short $Matches[1]
                        for ($z = 0; $z -lt 6; $z++) { $c = [regex]::Replace($c, '\(\(\w+\)([\w.]+)\)', '$1') }
                        $c = [regex]::Replace($c, '^([\w.]+) != null \? \1\.(\w+) : default\([\w?<>]+\)$', '$1.$2')
                        $c = $c -replace '^Root\.ErrorMessageTemplates\.', 'Application.Validation.ErrorMessageTemplates.'
                        $c = $c -replace '^Root\.', 'Application.'
                        return "= $c"
                    }
                }
            }
        }
        return "computed ($method)"
    }

    $nodes = [ordered]@{}
    foreach ($cls in $classes.Values) {
        $name = $cls.Name
        if ($name -in @('ModelApplicationCreatorInfo', 'ModelNodeListCreator') -or $name -in $ExcludeClasses) { continue }
        $ifaces = @([regex]::Matches(($cls.Bases -replace 'ModelNodeList<[^>]+>', ''), 'global::([\w.]+)') | ForEach-Object { $_.Groups[1].Value } |
            Where-Object { $_ -notmatch 'Model\.Core\.|IModelNode$' })
        $listOf = ''
        if ($cls.Bases -match 'ModelNodeList<global::([\w.]+)>') { $listOf = Short $Matches[1] }

        $declIface = @{}
        $vals = [ordered]@{}
        for ($k = $cls.Start; $k -le $cls.End; $k++) {
            $l = $lines[$k]
            if ($l -match 'DXDescriptionAttribute\(@"([\w.]+),(\w+)"\)') { $declIface[$Matches[2]] = $Matches[1] }
            if ($l -match 'nodeInfo\.AddValueInfo\("(\w+)", typeof\((.+?)\), (true|false), (true|false), "([\w.]*)", "([^"]*)"\);') {
                $vals[$Matches[1]] = [ordered]@{ Type = (Short $Matches[2]); Loc = ($Matches[3] -eq 'true'); RO = ($Matches[4] -eq 'true'); Src = $Matches[5]; Xml = ''; Def = ''; Module = '' }
                continue
            }
            $pn = $null; $def = $null
            if ($l -match 'nodeInfo\.AddXmlName\("(\w+)", "(\w+)"\)') { $vals[$Matches[1]].Xml = $Matches[2]; continue }
            elseif ($l -match 'nodeInfo\.AddDefaultValue\("(\w+)", new global::DevExpress\.ExpressApp\.Model\.Core\.ModelValuePersistentPathCalculator\(\)\);') { $pn = $Matches[1]; $def = '(none; reference by key)' }
            elseif ($l -match 'nodeInfo\.AddDefaultValue\("(\w+)", new global::DevExpress\.ExpressApp\.Model\.Core\.ModelValuePersistentPathCalculator\(\w+\.(\w+)\)\);') { $pn = $Matches[1]; $mn = $Matches[2]; $def = ParseDefaultMethod $cls $mn }
            elseif ($l -match 'nodeInfo\.AddDefaultValue\("(\w+)", Model\w+\.(\w+), (null|@"[^"]*")\);') { $pn = $Matches[1]; $mn = $Matches[2]; $def = ParseDefaultMethod $cls $mn }
            elseif ($l -match 'nodeInfo\.AddDefaultValue\("(\w+)", (.+)\);$') {
                $pn = $Matches[1]; $d = $Matches[2]
                if ($d -match '^@"(.*)"$') { $d = '"' + ($Matches[1] -replace '""', '\"') + '"' }
                else { $d = (Short $d) -replace '^\(\w+\)\((-?[\d.]+)\)$', '$1' }
                $def = $d
            }
            if ($pn) {
                if (-not $vals.Contains($pn)) { $vals[$pn] = [ordered]@{ Type = 'Int32? (IModelNode)'; Loc = $false; RO = $false; Src = ''; Xml = ''; Def = ''; Module = '' } }
                $vals[$pn].Def = $def
            }
        }
        foreach ($p in @($vals.Keys)) { $vals[$p].Module = ModuleOf $declIface[$p] }

        $items = @($listItems[$name] | Where-Object { $_[1] -notin $ExcludeClasses } | ForEach-Object { "<$($_[0])> -> $($_[1])" })
        $children = @($single[$name] | Where-Object { $_[1] -notin $ExcludeClasses } | ForEach-Object { $mm = ModuleOf $_[2]; "<$($_[0])> -> $($_[1])" + $(if ($mm) { " [$mm]" } else { '' }) })
        $nodes[$name] = [ordered]@{
            Elem     = @($elemNames[$name])
            Key      = $key[$name]
            Parents  = @($parents[$name])
            Gen      = $gen[$name]
            Ifaces   = @($ifaces | ForEach-Object { $mm = ModuleOf $_; (Short $_) + $(if ($mm) { " [$mm]" } else { '' }) })
            ListOf   = $listOf
            Items    = $items
            Children = $children
            Vals     = $vals
        }
    }
    return $nodes
}

# ---- Merge the dumps -------------------------------------------------------------------------
$dumps = [ordered]@{}
foreach ($k in $dumpPaths.Keys) { $dumps[$k] = Read-Dump $dumpPaths[$k] }
if ($PSCmdlet.ParameterSetName -eq 'Project' -and -not $DumpDir) { Remove-Item $dumpFolder -Recurse -Force }
$platformNames = @{ Blazor = 'Blazor'; Win = 'WinForms' }
# Modules each dump contains. A platform-agnostic module that only one dump loaded (the other application
# does not use it) says nothing about the other platform, so its attributes get no "X only" mark.
$dumpModules = @{}
foreach ($k in $dumps.Keys) {
    $dumpModules[$k] = @($dumps[$k].Values | ForEach-Object { $_.Vals.Values | ForEach-Object { $_.Module } } | Where-Object { $_ } | Sort-Object -Unique)
}
$platformModules = @('Blazor', 'Win')

function Union($lists) {
    $out = New-Object System.Collections.ArrayList
    foreach ($l in $lists) { foreach ($x in $l) { if ($x -and -not $out.Contains($x)) { [void]$out.Add($x) } } }
    return , $out
}

$allNames = Union @($dumps.Values | ForEach-Object { , @($_.Keys) })
$rendered = [ordered]@{}
foreach ($name in $allNames) {
    $present = @($dumps.Keys | Where-Object { $dumps[$_].Contains($name) })
    $nodes = @($present | ForEach-Object { $dumps[$_][$name] })
    $first = $nodes[0]

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("## $name")
    if ($present.Count -lt $dumps.Count) { [void]$sb.AppendLine("- Platform: $($platformNames[$present[0]]) only") }
    $elem = Union @($nodes | ForEach-Object { , $_.Elem })
    if ($elem.Count) { [void]$sb.AppendLine("- XML element: " + ($elem -join ', ')) }
    else { [void]$sb.AppendLine("- XML element: (base/abstract node type - not written directly)") }
    if ($first.Key) { [void]$sb.AppendLine("- Key attribute: $($first.Key)") }
    $parents = Union @($nodes | ForEach-Object { , $_.Parents })
    if ($parents.Count) { [void]$sb.AppendLine("- Parents: " + (($parents | Sort-Object) -join '; ')) }
    $gens = Union @($nodes | ForEach-Object { , @($_.Gen) })
    if ($gens.Count) { [void]$sb.AppendLine("- Nodes generator: " + ($gens -join ', ')) }
    $ifs = Union @($nodes | ForEach-Object { , $_.Ifaces })
    if ($ifs.Count) { [void]$sb.AppendLine("- Interfaces: " + ($ifs -join ', ')) }
    if ($first.ListOf) { [void]$sb.AppendLine("- List of: $($first.ListOf)") }
    $items = Union @($nodes | ForEach-Object { , $_.Items })
    if ($items.Count) { [void]$sb.AppendLine("- Items: " + ($items -join ', ')) }
    $ch = Union @($nodes | ForEach-Object { , $_.Children })
    if ($ch.Count) { [void]$sb.AppendLine("- Child nodes: " + ($ch -join ', ')) }

    $attrNames = Union @($nodes | ForEach-Object { , @($_.Vals.Keys) })
    if ($attrNames.Count) {
        [void]$sb.AppendLine("- Attributes:")
        foreach ($p in $attrNames) {
            $has = @($present | Where-Object { $dumps[$_][$name].Vals.Contains($p) })
            $vs = @($has | ForEach-Object { $dumps[$_][$name].Vals[$p] })
            $v = $vs[0]
            $s = "  - $p"
            if ($v.Xml) { $s += " (xml: $($v.Xml))" }
            $types = Union @($vs | ForEach-Object { , @($_.Type) })
            if ($types.Count -gt 1) { $s += ": " + (($has | ForEach-Object { "$($dumps[$_][$name].Vals[$p].Type) ($($platformNames[$_]))" }) -join ' / ') }
            else { $s += ": $($v.Type)" }
            $flags = @()
            if (@($vs | Where-Object { $_.Loc }).Count) { $flags += 'localizable' }
            if (@($vs | Where-Object { $_.RO }).Count) { $flags += 'read-only, not persisted' }
            if ($v.Src) { $flags += "values from $($v.Src)" }
            # Module flag: the contributing module. A platform-only attribute whose module does not name
            # the platform (a node that only one platform has) needs no extra flag: the node line says it.
            $mods = Union @($vs | ForEach-Object { , @($_.Module) })
            # Two platforms may name different declaring interfaces for one property when several interfaces
            # declare it; unless that is one extender per platform, keep the first dump's (Blazor's) module.
            $platformMods = @($mods | Where-Object { $_ -in $platformModules -or $_ -match '\.(Blazor|Win)$' })
            if ($mods.Count -gt 1 -and $platformMods.Count -ne $mods.Count) { $mods = @(@($vs | ForEach-Object { $_.Module } | Where-Object { $_ })[0]) }
            if ($mods.Count) { $flags += ($mods -join '; ') }
            $onlyOn = ''
            if ($dumps.Count -gt 1 -and $present.Count -eq $dumps.Count -and $has.Count -lt $dumps.Count) {
                $named = @($mods | Where-Object { $_ -in $platformModules -or $_ -match '\.(Blazor|Win)$' })
                $others = @($dumps.Keys | Where-Object { $_ -notin $has })
                $unknownElsewhere = @($mods | Where-Object { $m = $_; @($others | Where-Object { $dumpModules[$_] -notcontains $m }).Count })
                if (-not $named.Count -and -not $unknownElsewhere.Count) { $onlyOn = "$($platformNames[$has[0]]) only" }
            }
            if ($onlyOn) { $flags += $onlyOn }
            if ($flags.Count) { $s += " {" + ($flags -join '; ') + "}" }
            $defs = Union @($vs | ForEach-Object { , @($_.Def) })
            if ($defs.Count -gt 1 -or ($defs.Count -eq 1 -and $has.Count -gt 1 -and @($vs | Where-Object { -not $_.Def }).Count)) {
                $s += " default " + (($has | ForEach-Object { $d = $dumps[$_][$name].Vals[$p].Def; if (-not $d) { $d = '(none)' }; "$d ($($platformNames[$_]))" }) -join ', ')
            }
            elseif ($defs.Count -eq 1) { $s += " default " + $defs[0] }
            [void]$sb.AppendLine($s)
        }
    }
    [void]$sb.AppendLine()
    $rendered[$name] = $sb.ToString()
}

# ---- Group into files ----------------------------------------------------------------------
$groups = [ordered]@{
    'schema-validation.md'         = '^Model(Validation|Rule|MessageTemplate)'
    'schema-bomodel.md'            = '^Model(BOModel|Class$|ClassInterfaces|InterfaceLink|Member$|BOModelClassMembers|AppearanceRule|CommonFileTypeFilters|FileTypeFilter)'
    'schema-views.md'              = '^Model(Views|ListView|DetailView|DashboardView|CompositeView|Column|RichTextColumn|Band|MemberViewItem|PropertyEditor$|ViewItems|ActionContainerViewItem|ControlDetailItem|DashboardViewItem|StaticImage|StaticText|ReportDesignerViewItem|ViewLayout|Layout(Group|ElementWith|ViewItem)|TabbedGroup|Label$|Separator$|Splitter$|WinLayout|ListViewSplitLayout|SplitLayout|Sort|ListViewFilter|Variant|HiddenActions)'
    'schema-actions-navigation.md' = '^Model(Action|DisableReasons|Reason|Controller|ViewController|WindowController|ChoiceAction|BaseChoiceAction|Ribbon|NavigationItem|RootNavigationItems|DashboardNavigationItem|CreatableItem)'
    'schema-application.md'        = '.'
}
$source = (@($dumps.Keys | ForEach-Object { "a $($platformNames[$_])" }) -join ' and ') + ' application'
$moduleList = (Union @($dumpModules.Values)) | Where-Object { $_ -notin $platformModules } | Sort-Object
$header = @"
<!-- Generated by scripts/extract-model-schema.ps1 from XAF v$($script:DxVersion) generated model classes of
     $source (modules: $($moduleList -join ', '); and their platform modules). Do not edit by hand. -->
Notation: ``<Elem>`` = XAFML element name. "Key attribute" identifies the node among its siblings.
Attribute line: ``Name (xml: XmlName): Type {flags} default <how the default is obtained>``.
- ``default = Path.To.Value`` - inherited from another node (e.g. ``ModelMember.Caption``).
- ``default logic X.Get_Y`` - computed in code by a DomainLogic class (see references/generation-rules.md).
- ``{read-only, not persisted}`` - never write this attribute to XAFML. Exception: the node's key
  attribute (e.g. ``Name`` of ``<Class>``/``<Member>``) is always written - it identifies the node.
- ``{values from P}`` - value must be the key/Id of a node from list P.
- ``[Module]`` / ``{Module}`` - contributed by that module or platform extender; absent if the module is not used.
- Platforms: ``Blazor`` and ``*.Blazor`` = Blazor only; ``Win`` and ``*.Win`` = WinForms only; ``{Blazor; Win}`` =
  both platforms have it, each through its own extender, so write it to each platform's ``Model.xafml``.
  ``- Platform: X only`` on a node, or ``{X only}`` on an attribute, = only that platform has it.
  No platform mark = both platforms. ``default A (Blazor), B (WinForms)`` = the defaults differ.
- No ``default`` - the value is empty/zero/false unless a nodes generator sets it from code
  (attributes, type info). See references/generation-rules.md.


"@
if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir | Out-Null }
$assigned = @{}
foreach ($file in $groups.Keys) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("# Application Model schema: $([IO.Path]::GetFileNameWithoutExtension($file).Substring(7))")
    [void]$sb.AppendLine()
    [void]$sb.Append($header)
    $n = 0
    foreach ($cn in $rendered.Keys) {
        if ($assigned.ContainsKey($cn)) { continue }
        if ($cn -match $groups[$file]) { [void]$sb.Append($rendered[$cn]); $assigned[$cn] = $file; $n++ }
    }
    [IO.File]::WriteAllText((Join-Path $OutDir $file), $sb.ToString(), (New-Object Text.UTF8Encoding($false)))
    "$file : $n node types"
}
