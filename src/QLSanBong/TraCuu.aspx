<%@ Page Title="Tra cứu giờ trống" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TraCuu.aspx.cs" Inherits="QLSanBong.TraCuu" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .lich { border-collapse: collapse; width: 100%; }
        .lich th { background: #1b7f3b; color: #fff; padding: 8px; }
        .lich td { border: 1px solid #e0e8e0; padding: 6px; text-align: center; }
        .lich td.gio { font-weight: 600; background: #f4f8f4; }
        .o-trong a { display: inline-block; background: #e3f4e8; color: #1b7f3b; border: 1px solid #9fd3ae;
                     padding: 4px 12px; border-radius: 4px; text-decoration: none; font-weight: 600; }
        .o-trong a:hover { background: #1b7f3b; color: #fff; }
        .o-da-dat { background: #eeeeee; color: #888; }
        .o-qua-gio { background: #fafafa; color: #bbb; }
        .chu-thich span { display: inline-block; width: 14px; height: 14px; vertical-align: middle;
                          border: 1px solid #ccc; margin: 0 4px 0 12px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Tra cứu giờ trống</h2>

    <asp:Panel ID="pnlLoc" runat="server" CssClass="thanh-tim" DefaultButton="btnXem">
        Ngày đá:
        <asp:TextBox ID="txtNgay" runat="server" TextMode="Date" CssClass="o-nhap" Width="170px"></asp:TextBox>
        &nbsp; Loại sân:
        <asp:DropDownList ID="ddlLoaiSan" runat="server" CssClass="o-nhap" Width="160px"></asp:DropDownList>
        &nbsp;
        <asp:Button ID="btnXem" runat="server" Text="Xem lịch" CssClass="nut" OnClick="btnXem_Click" />
        <asp:RequiredFieldValidator ID="rfvNgay" runat="server" ControlToValidate="txtNgay"
            ErrorMessage="Vui lòng chọn ngày" CssClass="loi" Display="Dynamic" />
    </asp:Panel>

    <p>
        <asp:Label ID="lblTieuDe" runat="server" CssClass="thong-bao"></asp:Label>
        <span class="chu-thich">
            <span style="background:#e3f4e8"></span>Còn trống
            <span style="background:#eeeeee"></span>Đã có người đặt
            <span style="background:#fafafa"></span>Đã qua giờ
        </span>
    </p>

    <asp:Literal ID="litLich" runat="server"></asp:Literal>
</asp:Content>