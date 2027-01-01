# Windows' own controls, to hold ours against.
Add-Type -AssemblyName PresentationFramework
[xml]$x = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Title="Standard controls" Width="1280" Height="720" Left="10" Top="10" WindowStartupLocation="Manual">
  <DockPanel>
    <Menu DockPanel.Dock="Top"><MenuItem Header="_Edit"><MenuItem Header="Mark reviewed" InputGestureText="Ctrl+M"/><MenuItem Header="Names" IsCheckable="True" IsChecked="True"/><MenuItem Header="More"><MenuItem Header="Copy"/></MenuItem></MenuItem></Menu>
    <WrapPanel Orientation="Vertical" Margin="10">
      <Button Name="Ask" Content="Delete photo" Width="160" Margin="4"/>
      <Button Content="Send" IsEnabled="False" Width="160" Margin="4"/>
      <ToggleButton Content="Bold" Width="160" Margin="4"/>
      <CheckBox Content="Keep a copy" Margin="4"/>
      <CheckBox Content="All alerts" IsThreeState="True" IsChecked="{x:Null}" Margin="4"/>
      <GroupBox Header="Delivery method" Margin="4"><StackPanel><RadioButton Content="Pickup" IsChecked="True"/><RadioButton Content="Courier"/></StackPanel></GroupBox>
      <Slider Width="200" Maximum="100" Value="40" SmallChange="5" AutomationProperties.Name="Volume" Margin="4"/>
      <ProgressBar Width="200" Height="12" Value="25" AutomationProperties.Name="Uploading files" Margin="4"/>
      <Expander Header="Trips" Margin="4"><TextBlock Text="Lisbon"/></Expander>
      <Label Name="L" Content="Draft title" Target="{Binding ElementName=T}"/><TextBox Name="T" Width="200" Margin="4" AutomationProperties.HelpText="At least two letters" AutomationProperties.IsRequiredForForm="True"/>
      <PasswordBox Width="200" Margin="4" AutomationProperties.Name="Password"/>
      <TextBox Width="200" IsReadOnly="True" Text="12" AutomationProperties.Name="Number" Margin="4"/>
      <ComboBox Width="200" SelectedIndex="0" AutomationProperties.Name="Paper size" Margin="4"><ComboBoxItem>A4</ComboBoxItem><ComboBoxItem>A5</ComboBoxItem></ComboBox>
      <TabControl Width="260" Height="80" AutomationProperties.Name="Draft sections" Margin="4"><TabItem Header="Overview"><TextBlock Text="Private draft"/></TabItem><TabItem Header="Activity"><TextBlock Text="Created today"/></TabItem></TabControl>
      <ListBox Width="200" AutomationProperties.Name="Messages" Margin="4"><ListBoxItem>Ada</ListBoxItem><ListBoxItem>Ben</ListBoxItem></ListBox>
      <TreeView Width="200" AutomationProperties.Name="Folders" Margin="4"><TreeViewItem Header="Files"><TreeViewItem Header="Notes"/></TreeViewItem></TreeView>
      <DataGrid Name="G" Width="260" AutoGenerateColumns="False" CanUserAddRows="False" IsReadOnly="True" AutomationProperties.Name="Stock" Margin="4"><DataGrid.Columns><DataGridTextColumn Header="Item" Binding="{Binding Item}"/><DataGridTextColumn Header="Units" Binding="{Binding Units}" SortDirection="Ascending"/></DataGrid.Columns></DataGrid>
      <TextBlock Margin="4"><Hyperlink NavigateUri="https://example.com">Read the guide</Hyperlink></TextBlock>
      <TextBlock Text="Report" FontSize="20" AutomationProperties.HeadingLevel="Level1" Margin="4"/>
    </WrapPanel>
  </DockPanel>
</Window>
'@
$w = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $x))
$w.FindName('G').ItemsSource = @([pscustomobject]@{ Item = 'Ink'; Units = 12 }, [pscustomobject]@{ Item = 'Paper'; Units = 4 })
$w.FindName('Ask').Add_Click({ [System.Windows.MessageBox]::Show($w, 'It stays in Recently Deleted for 30 days.', 'Delete this photo?', 'OKCancel', 'Warning') | Out-Null })
$w.ShowDialog() | Out-Null
