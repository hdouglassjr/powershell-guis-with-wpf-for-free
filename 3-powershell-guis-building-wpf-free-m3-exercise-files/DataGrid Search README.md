# DataGrid search example

Run on Windows with Windows PowerShell in a single-threaded apartment (STA):

```powershell
powershell.exe -STA -File ".\3-powershell-guis-building-wpf-free-m3-exercise-files\DataGrid Search.ps1"
```

The grid uses local sample data. Type in the search box to filter names and
categories using a case-insensitive, literal substring; use the category
dropdown to narrow the results further. Clear the search and select **All** to
show every row. Each row has an editable status dropdown and note textbox.
Edits remain in memory while the window is open and are not saved.
