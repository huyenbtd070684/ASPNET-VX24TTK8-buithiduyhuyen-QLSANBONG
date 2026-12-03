<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DangNhap.aspx.cs" Inherits="QLSanBong.DangNhap" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Đăng nhập</h2>
    <table cellpadding="6">
        <tr>
            <td>Tên đăng nhập:</td>
            <td>
                <asp:TextBox ID="txtTenDangNhap" runat="server" CssClass="o-nhap" MaxLength="50"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvTenDangNhap" runat="server" ControlToValidate="txtTenDangNhap"
                    ErrorMessage="Vui lòng nhập tên đăng nhập" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td>Mật khẩu:</td>
            <td>
                <asp:TextBox ID="txtMatKhau" runat="server" CssClass="o-nhap" TextMode="Password"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau"
                    ErrorMessage="Vui lòng nhập mật khẩu" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td></td>
            <td><asp:CheckBox ID="chkGhiNho" runat="server" Text=" Ghi nhớ tên đăng nhập" /></td>
        </tr>
        <tr>
            <td></td>
            <td><asp:Button ID="btnDangNhap" runat="server" Text="Đăng nhập" CssClass="nut" OnClick="btnDangNhap_Click" /></td>
        </tr>
        <tr>
            <td></td>
            <td><asp:Label ID="lblThongBao" runat="server" CssClass="loi"></asp:Label></td>
        </tr>
    </table>
    <p>Chưa có tài khoản? <a href="DangKy.aspx">Đăng ký ngay</a></p>
</asp:Content>