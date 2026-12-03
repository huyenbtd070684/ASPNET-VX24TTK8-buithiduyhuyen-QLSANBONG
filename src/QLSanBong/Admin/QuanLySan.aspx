<%@ Page Title="Quản lý sân" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="QuanLySan.aspx.cs" Inherits="QLSanBong.Admin.QuanLySan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .anh-nho { width: 90px; height: 60px; object-fit: cover; border-radius: 4px; background: #2e9e52; }
        .nut-do { background: #c62828; }
        .khung-nhap { border: 1px solid #dfe9df; border-radius: 8px; padding: 16px; margin-bottom: 20px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2 style="margin-top:0">Quản lý sân</h2>

    <!-- Ô nhập: thêm mới hoặc sửa -->
    <div class="khung-nhap">
        <h3 style="margin-top:0"><asp:Literal ID="litTieuDeForm" runat="server" Text="Thêm sân mới" /></h3>
        <asp:HiddenField ID="hfMaSan" runat="server" />
        <table cellpadding="6">
            <tr>
                <td>Tên sân (*):</td>
                <td>
                    <asp:TextBox ID="txtTenSan" runat="server" CssClass="o-nhap" MaxLength="50"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvTenSan" runat="server" ControlToValidate="txtTenSan"
                        ErrorMessage="Vui lòng nhập tên sân" CssClass="loi" Display="Dynamic" ValidationGroup="San" />
                </td>
            </tr>
            <tr>
                <td>Loại sân (*):</td>
                <td><asp:DropDownList ID="ddlLoaiSan" runat="server" CssClass="o-nhap"></asp:DropDownList></td>
            </tr>
            <tr>
                <td>Mô tả:</td>
                <td><asp:TextBox ID="txtMoTa" runat="server" CssClass="o-nhap" TextMode="MultiLine" Rows="2" Width="420px"></asp:TextBox></td>
            </tr>
            <tr>
                <td>Trạng thái:</td>
                <td>
                    <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-nhap">
                        <asp:ListItem>Hoạt động</asp:ListItem>
                        <asp:ListItem>Bảo trì</asp:ListItem>
                    </asp:DropDownList>
                </td>
            </tr>
            <tr>
                <td>Ảnh sân:</td>
                <td>
                    <asp:FileUpload ID="fuHinhAnh" runat="server" accept=".jpg,.jpeg,.png" />
                    <span style="color:#666; font-size:13px">(JPG hoặc PNG, tối đa 2 MB)</span>
                    <br />
                    <asp:Image ID="imgHienTai" runat="server" CssClass="anh-nho" Visible="false" />
                    <asp:HiddenField ID="hfHinhAnhCu" runat="server" />
                </td>
            </tr>
            <tr>
                <td></td>
                <td>
                    <asp:Button ID="btnLuu" runat="server" Text="Thêm sân" CssClass="nut" OnClick="btnLuu_Click" ValidationGroup="San" />
                    <asp:Button ID="btnHuy" runat="server" Text="Làm mới" CssClass="nut" OnClick="btnHuy_Click" CausesValidation="false" />
                </td>
            </tr>
        </table>
        <asp:Label ID="lblThongBao" runat="server" CssClass="thong-bao"></asp:Label>
    </div>

    <!-- Danh sách sân -->
    <asp:GridView ID="gvSan" runat="server" AutoGenerateColumns="false" CssClass="luoi" GridLines="None"
        DataKeyNames="MaSan" OnRowCommand="gvSan_RowCommand" EmptyDataText="Chưa có sân nào.">
        <Columns>
            <asp:BoundField DataField="MaSan" HeaderText="Mã" />
            <asp:TemplateField HeaderText="Ảnh">
                <ItemTemplate>
                    <img class="anh-nho" src='<%# ResolveUrl("~/Images/" + Eval("HinhAnh")) %>' alt="" onerror="this.style.visibility='hidden'" />
                </ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="TenSan" HeaderText="Tên sân" />
            <asp:BoundField DataField="TenLoai" HeaderText="Loại sân" />
            <asp:BoundField DataField="MoTa" HeaderText="Mô tả" />
            <asp:BoundField DataField="TrangThai" HeaderText="Trạng thái" />
            <asp:TemplateField HeaderText="Thao tác">
                <ItemTemplate>
                    <asp:Button ID="btnSua" runat="server" Text="Sửa" CssClass="nut" CausesValidation="false"
                        CommandName="Sua" CommandArgument='<%# Eval("MaSan") %>' />
                    <asp:Button ID="btnXoa" runat="server" Text="Xóa" CssClass="nut nut-do" CausesValidation="false"
                        CommandName="Xoa" CommandArgument='<%# Eval("MaSan") %>'
                        OnClientClick="return confirm('Xóa sân này?');" />
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>
</asp:Content>