
<%@ Page Language="C#" AutoEventWireup="true"
    CodeFile="PersonManagement.aspx.cs"
    Inherits="PersonManagementPage" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Person Management - Smart Photo Gallery</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />

    <style>
        body {
            margin: 0;
            padding: 30px;
            font-family: Arial, sans-serif;
            background: #f3f5fa;
            color: #172b4d;
        }

        .container { max-width: 1250px; margin: auto; }

        .card {
            background: white;
            padding: 30px;
            margin-bottom: 28px;
            border-radius: 14px;
            box-shadow: 0 4px 18px rgba(0,0,0,.05);
        }

        h2 { margin-top: 0; margin-bottom: 25px; }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 22px;
        }

        .field { margin-bottom: 20px; }

        label {
            display: block;
            font-weight: bold;
            margin-bottom: 10px;
        }

        .form-control {
            box-sizing: border-box;
            width: 100%;
            padding: 14px;
            border: 1px solid #d4dbea;
            border-radius: 9px;
            font-size: 16px;
        }

        .help {
            color: #718096;
            font-size: 13px;
            margin-top: 8px;
        }

        .btn {
            background: #405cf5;
            color: white;
            border: none;
            padding: 15px 25px;
            border-radius: 9px;
            font-weight: bold;
            font-size: 15px;
            cursor: pointer;
        }

        .btn:hover { background: #3048d5; }

        .message {
            display: block;
            padding: 13px;
            border-radius: 8px;
            margin: 20px 0;
            line-height: 1.5;
        }

        .success { background: #e7f8ed; color: #18733a; }
        .error { background: #fff0f0; color: #c62828; }

        .table-wrapper { overflow-x: auto; }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 750px;
        }

        th {
            background: #f4f6fb;
            color: #52627c;
            text-align: left;
            padding: 16px;
        }

        td {
            padding: 17px 16px;
            border-bottom: 1px solid #e8edf5;
        }

        .count {
            display: inline-block;
            background: #edf1ff;
            color: #405cf5;
            padding: 8px 13px;
            border-radius: 20px;
            font-weight: bold;
        }

        .delete-btn {
            background: #dc3545;
            color: white;
            border: none;
            padding: 9px 16px;
            border-radius: 7px;
            cursor: pointer;
            font-weight: bold;
        }

        .delete-btn:hover { background: #b02a37; }

        .empty {
            padding: 25px;
            text-align: center;
            color: #718096;
        }

        @media(max-width:700px) {
            body { padding: 12px; }
            .card { padding: 18px; }
            .form-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

<div class="container">

    <div class="card">
        <h2>Register New Person</h2>

        <div class="form-grid">
            <div class="field">
                <label>Person Name *</label>
                <asp:TextBox ID="txtPersonName" runat="server"
                    CssClass="form-control"
                    MaxLength="150"
                    placeholder="Enter person name">
                </asp:TextBox>
            </div>

            <div class="field">
                <label>Designation *</label>
                <asp:TextBox ID="txtDesignation" runat="server"
                    CssClass="form-control"
                    MaxLength="150"
                    placeholder="Enter designation">
                </asp:TextBox>
            </div>
        </div>

        <div class="field">
            <label>Reference Photograph *</label>

            <asp:FileUpload ID="fuReferencePhoto" runat="server"
                CssClass="form-control" />

            <div class="help">
                Allowed formats: JPG, JPEG, PNG and BMP.
                Maximum size: 10 MB. Use a clear photograph with one visible face.
            </div>
        </div>

        <asp:Label ID="lblMessage" runat="server"
            EnableViewState="false">
        </asp:Label>

        <asp:Button ID="btnRegister" runat="server"
            Text="Register Person"
            CssClass="btn"
            OnClick="btnRegister_Click" />
    </div>

    <div class="card">
        <h2>Registered People</h2>

        <div class="table-wrapper">

            <asp:Repeater ID="rptPersons" runat="server"
                OnItemCommand="rptPersons_ItemCommand">

                <HeaderTemplate>
                    <table>
                        <thead>
                            <tr>
                                <th>Person ID</th>
                                <th>Person Name</th>
                                <th>Designation</th>
                                <th>Registration Date</th>
                                <th>Matched Photos</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>

                <ItemTemplate>
                    <tr>
                        <td><%#: Eval("SerialNo") %></td>
                        <td><%#: Eval("PersonName") %></td>
                        <td><%#: Eval("Designation") %></td>
                        <td><%#: Eval("CreatedAt") %></td>

                        <td>
                            <span class="count">
                                <%#: Eval("MatchedPhotos") %>
                            </span>
                        </td>

                        <td>
                            <asp:Button ID="btnDelete" runat="server"
                                Text="Delete"
                                CssClass="delete-btn"
                                CommandName="DeletePerson"
                                CommandArgument='<%# Eval("PersonId") %>'
                                CausesValidation="false"
                                OnClientClick="return confirm('Are you sure you want to delete this person and their face matches?');" />
                        </td>
                    </tr>
                </ItemTemplate>

                <FooterTemplate>
                        </tbody>
                    </table>
                </FooterTemplate>

            </asp:Repeater>

            <asp:Panel ID="pnlEmpty" runat="server"
                Visible="false" CssClass="empty">
                No registered people found.
            </asp:Panel>

        </div>
    </div>

</div>
</form>
</body>
</html>
