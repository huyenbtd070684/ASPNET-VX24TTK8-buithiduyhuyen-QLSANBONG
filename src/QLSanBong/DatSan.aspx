<%@ Page Title="Đặt sân" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DatSan.aspx.cs" Inherits="QLSanBong.DatSan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Đặt sân</h2>
    <p>Xin chào <b><asp:Literal ID="litHoTen" runat="server" /></b>, vui lòng chọn sân, ngày và khung giờ muốn đặt.</p>

    <table cellpadding="6">
        <tr>
            <td>Sân (*):</td>
            <td>
                <asp:DropDownList ID="ddlSan" runat="server" CssClass="o-nhap"
                    AutoPostBack="true" OnSelectedIndexChanged="CapNhatGia"></asp:DropDownList>
                <asp:RequiredFieldValidator ID="rfvSan" runat="server" ControlToValidate="ddlSan" InitialValue=""
                    ErrorMessage="Vui lòng chọn sân" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td>Ngày đá (*):</td>
            <td>
                <asp:TextBox ID="txtNgay" runat="server" TextMode="Date" CssClass="o-nhap"
                    AutoPostBack="true" OnTextChanged="CapNhatGia"></asp:TextBox>
                <asp:RequiredFieldValidator ID="rfvNgay" runat="server" ControlToValidate="txtNgay"
                    ErrorMessage="Vui lòng chọn ngày" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td>Khung giờ (*):</td>
            <td>
                <asp:DropDownList ID="ddlKhungGio" runat="server" CssClass="o-nhap"
                    AutoPostBack="true" OnSelectedIndexChanged="CapNhatGia"></asp:DropDownList>
                <asp:RequiredFieldValidator ID="rfvKhungGio" runat="server" ControlToValidate="ddlKhungGio" InitialValue=""
                    ErrorMessage="Vui lòng chọn khung giờ" CssClass="loi" Display="Dynamic" />
            </td>
        </tr>
        <tr>
            <td>Ghi chú:</td>
            <td>
                <asp:TextBox ID="txtGhiChu" runat="server" CssClass="o-nhap" TextMode="MultiLine"
                    Rows="3" MaxLength="255" placeholder="Ví dụ: cần thêm áo bib, nước uống..."></asp:TextBox>
            </td>
        </tr>
        <tr>
            <td>Giá tạm tính:</td>
            <td><asp:Label ID="lblGia" runat="server" CssClass="gia" Font-Size="18px"></asp:Label></td>
        </tr>
        <tr>
            <td></td>
            <td>
                <asp:Button ID="btnDatSan" runat="server" Text="Xác nhận đặt sân" CssClass="nut" OnClick="btnDatSan_Click" />
                &nbsp; <a href="TraCuu.aspx">Xem lịch trống</a>
            </td>
        </tr>
        <tr>
            <td></td>
            <td><asp:Label ID="lblThongBao" runat="server" CssClass="loi"></asp:Label></td>
        </tr>
    </table>
</asp:Content>