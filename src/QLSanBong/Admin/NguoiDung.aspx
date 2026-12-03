<%@ Page Title="Người dùng" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="NguoiDung.aspx.cs" Inherits="QLSanBong.Admin.NguoiDung" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .tt { padding: 2px 10px; border-radius: 12px; font-size: 13px; font-weight: 600; white-space: nowrap; }
        .tt-hoatdong { background: #e3f4e8; color: #1b7f3b; }
        .tt-khoa { background: #fde2e2; color: #c62828; }
        .nut-do { background: #c62828; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2 style="margin-top:0">Người dùng</h2>

    <asp:Panel ID="pnlTim" runat="server" CssClass="thanh-tim" DefaultButton="btnTim">
        Tìm:
        <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap" placeholder="Tên, tên đăng nhập, điện thoại, email"></asp:TextBox>
        &nbsp; Vai trò:
        <asp:DropDownList ID="ddlVaiTro" runat="server" CssClass="o-nhap" Width="150px">
            <asp:ListItem Value="">-- Tất cả --</asp:ListItem>
            <asp:ListItem Value="KhachHang">Khách hàng</asp:ListItem>
            <asp:ListItem Value="Admin">Quản trị</asp:ListItem>
        </asp:DropDownList>
        &nbsp;
        <asp:Button ID="btnTim" runat="server" Text="Tìm" CssClass="nut" OnClick="btnTim_Click" />
        <asp:Button ID="btnXoaLoc" runat="server" Text="Xóa lọc" CssClass="nut" OnClick="btnXoaLoc_Click" />
    </asp:Panel>

    <p><asp:Label ID="lblThongBao" runat="server" CssClass="thong-bao"></asp:Label></p>

    <asp:GridView ID="gvNguoiDung" runat="server" AutoGenerateColumns="false" CssClass="luoi" GridLines="None"
        DataKeyNames="MaND" AllowPaging="true" PageSize="15"
        OnPageIndexChanging="gvNguoiDung_PageIndexChanging"
        OnRowDataBound="gvNguoiDung_RowDataBound" OnRowCommand="gvNguoiDung_RowCommand"
        EmptyDataText="Không tìm thấy người dùng nào.">
        <Columns>
            <asp:BoundField DataField="MaND" HeaderText="Mã" />
            <asp:BoundField DataField="TenDangNhap" HeaderText="Tên đăng nhập" />
            <asp:BoundField DataField="HoTen" HeaderText="Họ tên" />
            <asp:BoundField DataField="SoDienThoai" HeaderText="Điện thoại" />
            <asp:BoundField DataField="Email" HeaderText="Email" />
            <asp:BoundField DataField="VaiTro" HeaderText="Vai trò" />
            <asp:BoundField DataField="SoDon" HeaderText="Số đơn" />
            <asp:BoundField DataField="NgayTao" HeaderText="Ngày tạo" DataFormatString="{0:dd/MM/yyyy}" />
            <asp:TemplateField HeaderText="Trạng thái">
                <ItemTemplate>
                    <asp:Label ID="lblTrangThai" runat="server" CssClass="tt"></asp:Label>
                </ItemTemplate>
            </asp:TemplateField>
            <asp:TemplateField HeaderText="Thao tác">
                <ItemTemplate>
                    <asp:Button ID="btnKhoa" runat="server" Text="Khóa" CssClass="nut nut-do"
                        CommandName="Khoa" CommandArgument='<%# Eval("MaND") %>'
                        OnClientClick="return confirm('Khóa tài khoản này?');" />
                    <asp:Button ID="btnMoKhoa" runat="server" Text="Mở khóa" CssClass="nut"
                        CommandName="MoKhoa" CommandArgument='<%# Eval("MaND") %>' />
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>
</asp:Content>