Option Compare Database
Option Explicit

Public Sub ExportSchemaAndSource()
    Dim db As DAO.Database
    Dim root As String

    Set db = CurrentDb
    root = CurrentProject.Path & "\schema-export"
    EnsureFolder root

    ExportTablesAndFields db, root
    ExportIndexes db, root
    ExportRelations db, root
    ExportQueries db, root
    ExportSourceText root

    MsgBox "Export complete: " & root, vbInformation
End Sub

Private Sub EnsureFolder(ByVal folderPath As String)
    If Dir(folderPath, vbDirectory) = "" Then MkDir folderPath
End Sub

Private Sub WriteCsvLine(ByVal fileNo As Integer, ByVal values As Variant)
    Dim i As Long
    Dim s As String
    Dim v As String

    For i = LBound(values) To UBound(values)
        v = CStr(values(i))
        v = Replace(v, """", """""")
        If InStr(1, v, ",", vbBinaryCompare) > 0 _
           Or InStr(1, v, vbCr, vbBinaryCompare) > 0 _
           Or InStr(1, v, vbLf, vbBinaryCompare) > 0 Then
            v = """" & v & """"
        End If
        If i > LBound(values) Then s = s & ","
        s = s & v
    Next i

    Print #fileNo, s
End Sub

Private Sub ExportTablesAndFields(ByVal db As DAO.Database, ByVal root As String)
    Dim fileNo As Integer
    Dim td As DAO.TableDef
    Dim fld As DAO.Field

    fileNo = FreeFile
    Open root & "\tables.csv" For Output As #fileNo
    WriteCsvLine fileNo, Array("TableName", "FieldName", "Type", "Size", "Ordinal", "Required", "AllowZeroLength", "DefaultValue")

    For Each td In db.TableDefs
        If Left$(td.Name, 4) <> "MSys" And Left$(td.Name, 1) <> "~" Then
            For Each fld In td.Fields
                WriteCsvLine fileNo, Array( 
                    td.Name, 
                    fld.Name, 
                    CStr(fld.Type), 
                    CStr(fld.Size), 
                    CStr(fld.OrdinalPosition), 
                    CStr(fld.Required), 
                    CStr(fld.AllowZeroLength), 
                    Nz(fld.DefaultValue, "") 
                )
            Next fld
        End If
    Next td

    Close #fileNo
End Sub

Private Sub ExportIndexes(ByVal db As DAO.Database, ByVal root As String)
    Dim fileNo As Integer
    Dim td As DAO.TableDef
    Dim idx As DAO.Index
    Dim i As Integer
    Dim fieldList As String

    fileNo = FreeFile
    Open root & "\indexes.csv" For Output As #fileNo
    WriteCsvLine fileNo, Array("TableName", "IndexName", "Primary", "Unique", "Fields")

    For Each td In db.TableDefs
        If Left$(td.Name, 4) <> "MSys" And Left$(td.Name, 1) <> "~" Then
            For Each idx In td.Indexes
                fieldList = ""
                For i = 0 To idx.Fields.Count - 1
                    If i > 0 Then fieldList = fieldList & "+"
                    fieldList = fieldList & idx.Fields(i).Name
                Next i

                WriteCsvLine fileNo, Array( 
                    td.Name, 
                    idx.Name, 
                    CStr(idx.Primary), 
                    CStr(idx.Unique), 
                    fieldList 
                )
            Next idx
        End If
    Next td

    Close #fileNo
End Sub

Private Sub ExportRelations(ByVal db As DAO.Database, ByVal root As String)
    Dim fileNo As Integer
    Dim rel As DAO.Relation

    fileNo = FreeFile
    Open root & "\relations.csv" For Output As #fileNo
    WriteCsvLine fileNo, Array("RelationName", "PrimaryTable", "ForeignTable", "Attributes")

    For Each rel In db.Relations
        WriteCsvLine fileNo, Array( 
            rel.Name, 
            rel.Table, 
            rel.ForeignTable, 
            CStr(rel.Attributes) 
        )
    Next rel

    Close #fileNo
End Sub

Private Sub ExportQueries(ByVal db As DAO.Database, ByVal root As String)
    Dim fileNo As Integer
    Dim qdf As DAO.QueryDef

    fileNo = FreeFile
    Open root & "\queries.csv" For Output As #fileNo
    WriteCsvLine fileNo, Array("QueryName", "SQL")

    For Each qdf In db.QueryDefs
        If Left$(qdf.Name, 1) <> "~" Then
            WriteCsvLine fileNo, Array(qdf.Name, qdf.SQL)
        End If
    Next qdf

    Close #fileNo
End Sub

Private Sub ExportSourceText(ByVal root As String)
    Dim obj As AccessObject
    Dim subdir As String

    subdir = root & "\forms"
    EnsureFolder subdir
    For Each obj In CurrentProject.AllForms
        Application.SaveAsText acForm, obj.Name, subdir & "\" & obj.Name & ".txt"
    Next obj

    subdir = root & "\reports"
    EnsureFolder subdir
    For Each obj In CurrentProject.AllReports
        Application.SaveAsText acReport, obj.Name, subdir & "\" & obj.Name & ".txt"
    Next obj

    subdir = root & "\modules"
    EnsureFolder subdir
    For Each obj In CurrentProject.AllModules
        Application.SaveAsText acModule, obj.Name, subdir & "\" & obj.Name & ".txt"
    Next obj

    subdir = root & "\queries"
    EnsureFolder subdir
    For Each obj In CurrentProject.AllQueries
        Application.SaveAsText acQuery, obj.Name, subdir & "\" & obj.Name & ".txt"
    Next obj
End Sub
