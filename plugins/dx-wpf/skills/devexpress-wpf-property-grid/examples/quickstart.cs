// DevExpress WPF Property Grid — Quickstart (C#)
// Demonstrates: auto-generate from CLR object, custom definitions, categories, value-change tracking

using System;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Windows;
using DevExpress.Xpf.PropertyGrid;

namespace MyApp;

// ------------------------------------------------------------------
// 1. Data object — auto-generated editors
// ------------------------------------------------------------------
public enum Gender { Male, Female }

public class Customer {
    public int Id { get; set; } = 1;

    [Display(Name = "First Name", GroupName = "Personal")]
    public string FirstName { get; set; } = "Nancy";

    [Display(Name = "Last Name", GroupName = "Personal")]
    public string LastName { get; set; } = "Davolio";

    [Display(GroupName = "Personal")]
    public Gender Gender { get; set; } = Gender.Female;

    [Display(Name = "Birth Date", GroupName = "Personal")]
    public DateTime BirthDate { get; set; } = new DateTime(1948, 8, 12);

    [Display(GroupName = "Contact")]
    public string Phone { get; set; } = "7138638137";

    [Display(GroupName = "Contact")]
    public string Email { get; set; } = "nancy@example.com";
}

// ------------------------------------------------------------------
// 2. Code-behind — bind SelectedObject
//
// XAML (see quickstart.xaml):
//   <dxprg:PropertyGridControl SelectedObject="{Binding Customer}"
//                              CellValueChanged="OnCellValueChanged"/>
// ------------------------------------------------------------------
public partial class MainWindow : Window {
    public Customer Customer { get; } = new();

    public MainWindow() {
        InitializeComponent();
        DataContext = this;
    }

    // ------------------------------------------------------------------
    // 4. Listen for property value changes (PropertyGridControl.CellValueChanged)
    // ------------------------------------------------------------------
    void OnCellValueChanged(object sender, CellValueChangedEventArgs e) {
        System.Diagnostics.Debug.WriteLine($"{e.Row.FullPath} changed to {e.NewValue}");
    }
}

// ------------------------------------------------------------------
// 3. Selective property definitions (hide/reorder/customize editors)
//
// XAML:
//   <dxprg:PropertyGridControl SelectedObject="{Binding Customer}"
//                              ShowProperties="WithPropertyDefinitions">
//       <dxprg:PropertyDefinition Path="Id" IsReadOnly="True"/>
//       <dxprg:PropertyDefinition Path="FirstName" Header="First Name"/>
//       <dxprg:PropertyDefinition Path="LastName"  Header="Last Name"/>
//       <dxprg:PropertyDefinition Path="BirthDate" Header="Birth Date"/>
//   </dxprg:PropertyGridControl>
// ------------------------------------------------------------------
