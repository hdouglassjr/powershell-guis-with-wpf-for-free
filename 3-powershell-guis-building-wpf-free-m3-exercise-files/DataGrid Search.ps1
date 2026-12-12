Add-Type -AssemblyName PresentationFramework

if ([System.Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    throw 'This example requires an STA thread. Run it with powershell.exe -STA.'
}

[xml]$Form = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="DataGrid Search Example" Height="400" Width="720"
        MinHeight="300" MinWidth="550" WindowStartupLocation="CenterScreen">
    <DockPanel Margin="12">
        <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,10">
            <Label Content="Search name or category:" Target="{Binding ElementName=SearchText}" VerticalAlignment="Center"/>
            <TextBox Name="SearchText" Width="180" Margin="4,0,12,0" VerticalContentAlignment="Center"/>
            <Label Content="Category:" Target="{Binding ElementName=CategoryFilter}" VerticalAlignment="Center"/>
            <ComboBox Name="CategoryFilter" Width="120" Margin="4,0,0,0" VerticalContentAlignment="Center"/>
        </StackPanel>
        <TextBlock DockPanel.Dock="Bottom" Margin="0,10,0,0"
                   Text="Edit a status or note directly in the grid. Changes are kept in memory only."/>
        <DataGrid Name="ResultsGrid" AutoGenerateColumns="False" CanUserAddRows="False"
                  IsReadOnly="True" HeadersVisibility="Column" CanUserSortColumns="True">
            <DataGrid.Columns>
                <DataGridTextColumn Header="Name" Binding="{Binding Name}" Width="*"/>
                <DataGridTextColumn Header="Category" Binding="{Binding Category}" Width="120"/>
                <DataGridTemplateColumn Header="Status" Width="120">
                    <DataGridTemplateColumn.CellTemplate>
                        <DataTemplate>
                            <ComboBox SelectedValuePath="Content"
                                      SelectedValue="{Binding Status, Mode=TwoWay, UpdateSourceTrigger=PropertyChanged}">
                                <ComboBoxItem Content="New"/>
                                <ComboBoxItem Content="In progress"/>
                                <ComboBoxItem Content="Done"/>
                            </ComboBox>
                        </DataTemplate>
                    </DataGridTemplateColumn.CellTemplate>
                </DataGridTemplateColumn>
                <DataGridTemplateColumn Header="Note" Width="*">
                    <DataGridTemplateColumn.CellTemplate>
                        <DataTemplate>
                            <TextBox Text="{Binding Note, Mode=TwoWay, UpdateSourceTrigger=PropertyChanged}"/>
                        </DataTemplate>
                    </DataGridTemplateColumn.CellTemplate>
                </DataGridTemplateColumn>
            </DataGrid.Columns>
        </DataGrid>
    </DockPanel>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $Form
$window = [Windows.Markup.XamlReader]::Load($reader)
$searchText = $window.FindName('SearchText')
$categoryFilter = $window.FindName('CategoryFilter')
$resultsGrid = $window.FindName('ResultsGrid')

$items = [System.Collections.ArrayList]@(
    [pscustomobject]@{ Name = 'Laptop setup'; Category = 'Hardware'; Status = 'New'; Note = 'Prepare a laptop' }
    [pscustomobject]@{ Name = 'Replace monitor'; Category = 'Hardware'; Status = 'In progress'; Note = 'Check the cable' }
    [pscustomobject]@{ Name = 'Install editor'; Category = 'Software'; Status = 'Done'; Note = 'Install updates' }
    [pscustomobject]@{ Name = 'Configure email'; Category = 'Software'; Status = 'New'; Note = 'Create profile' }
)

$categoryFilter.ItemsSource = @('All', 'Hardware', 'Software')
$categoryFilter.SelectedIndex = 0
$view = [System.Windows.Data.CollectionViewSource]::GetDefaultView($items)
$view.Filter = [Predicate[object]] {
    param($item)

    $query = $searchText.Text.Trim()
    $matchesText = $query.Length -eq 0 -or
    $item.Name.IndexOf($query, [System.StringComparison]::OrdinalIgnoreCase) -ge 0 -or
    $item.Category.IndexOf($query, [System.StringComparison]::OrdinalIgnoreCase) -ge 0
    $matchesCategory = $categoryFilter.SelectedItem -eq 'All' -or
    $item.Category -eq $categoryFilter.SelectedItem
    return $matchesText -and $matchesCategory
}
$resultsGrid.ItemsSource = $view

$searchText.Add_TextChanged({ $view.Refresh() })
$categoryFilter.Add_SelectionChanged({ $view.Refresh() })

[void]$window.ShowDialog()
