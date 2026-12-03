<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DangKy.aspx.cs" Inherits="QLSanBong.DangKy" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Đăng ký tài khoản</h2>
    <table cellpadding="6">
        <tr>
            <td>Tên đăng nhập (*):</td>
            <td>
                <asp:TextBox ID="txtTenDangNhap" runat="server" CssClass="o-nhap" MaxLength="50"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvTenDangNhap" runat="server" ControlToValidate="txtTenDangNhap"
                    ErrorMessage="Vui lòng nhập tên đăng nhập" CssClass="loi" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="revTenDangNhap" runat="server" ControlToValidate="txtTenDangNhap"
                    ValidationExpression="^[a-zA-Z0-9_]{4,50}$"
                    ErrorMessage="Từ 4 ký tự, chỉ gồm chữ không dấu, số và dấu _" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td>Mật khẩu (*):</td>
            <td>
                <asp:TextBox ID="txtMatKhau" runat="server" CssClass="o-nhap" TextMode="Password"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvMatKhau" runat="server" ControlToValidate="txtMatKhau"
                    ErrorMessage="Vui lòng nhập mật khẩu" CssClass="loi" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="revMatKhau" runat="server" ControlToValidate="txtMatKhau"
                    ValidationExpression="^.{6,}$"
                    ErrorMessage="Mật khẩu ít nhất 6 ký tự" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td>Nhập lại mật khẩu (*):</td>
            <td>
                <asp:TextBox ID="txtNhapLai" runat="server" CssClass="o-nhap" TextMode="Password"></asp:TextBox>
                <asp:CompareValidator ID="cvNhapLai" runat="server" ControlToValidate="txtNhapLai"
                    ControlToCompare="txtMatKhau"
                    ErrorMessage="Mật khẩu nhập lại không khớp" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td>Họ tên (*):</td>
            <td>
                <asp:TextBox ID="txtHoTen" runat="server" CssClass="o-nhap" MaxLength="100"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen"
                    ErrorMessage="Vui lòng nhập họ tên" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td>Số điện thoại (*):</td>
            <td>
                <asp:TextBox ID="txtSoDienThoai" runat="server" CssClass="o-nhap" MaxLength="10"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvSoDienThoai" runat="server" ControlToValidate="txtSoDienThoai"
                    ErrorMessage="Vui lòng nhập số điện thoại" CssClass="loi" Display="Dynamic" />
                <asp:RegularExpressionValidator ID="revSoDienThoai" runat="server" ControlToValidate="txtSoDienThoai"
                    ValidationExpression="^0\d{9}$"
                    ErrorMessage="Số điện thoại gồm 10 số, bắt đầu bằng 0" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td>Email:</td>
            <td>
                <asp:TextBox ID="txtEmail" runat="server" CssClass="o-nhap" MaxLength="100"></asp:TextBox>
                <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                    ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                    ErrorMessage="Email không hợp lệ" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td></td>
            <td><asp:Button ID="btnDangKy" runat="server" Text="Đăng ký" CssClass="nut" OnClick="btnDangKy_Click" /></td>
        </tr>
        <tr>
            <td></td>
            <td><asp:Label ID="lblThongBao" runat="server" CssClass="loi"></asp:Label></td>
        </tr>
    </table>
    <p>Đã có tài khoản? <a href="DangNhap.aspx">Đăng nhập</a></p>
</asp:Content>