<%@ Page Title="Thống kê" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="ThongKe.aspx.cs" Inherits="QLSanBong.Admin.ThongKe" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .bieu-do { margin: 8px 0 24px; }
        .bd-dong { display: flex; align-items: center; margin-bottom: 8px; }
        .bd-ten { width: 90px; font-weight: 600; }
        .bd-thanh { height: 26px; background: linear-gradient(90deg, #2e9e52, #1b7f3b); border-radius: 4px; min-width: 2px; }
        .bd-so { margin-left: 10px; font-weight: 600; color: #145f2c; white-space: nowrap; }
        .nut-xanh-duong { background: #1d5fa8; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2 style="margin-top:0">Thống kê doanh thu</h2>

    <asp:Panel ID="pnlLoc" runat="server" CssClass="thanh-tim" DefaultButton="btnXem">
        Từ ngày:
        <asp:TextBox ID="txtTuNgay" runat="server" TextMode="Date" CssClass="o-nhap" Width="160px"></asp:TextBox>
        &nbsp; Đến ngày:
        <asp:TextBox ID="txtDenNgay" runat="server" TextMode="Date" CssClass="o-nhap" Width="160px"></asp:TextBox>
        &nbsp; Loại sân:
        <asp:DropDownList ID="ddlLoaiSan" runat="server" CssClass="o-nhap" Width="150px"></asp:DropDownList>
        &nbsp;
        <asp:Button ID="btnXem" runat="server" Text="Xem thống kê" CssClass="nut" OnClick="btnXem_Click" />
        <asp:Button ID="btnXuatXml" runat="server" Text="Xuất XML" CssClass="nut nut-xanh-duong" OnClick="btnXuatXml_Click" />
        <asp:CompareValidator ID="cvNgay" runat="server" ControlToValidate="txtDenNgay" ControlToCompare="txtTuNgay"
            Operator="GreaterThanEqual" Type="Date" ErrorMessage="Đến ngày phải sau hoặc bằng Từ ngày"
            CssClass="loi" Display="Dynamic" />
    </asp:Panel>

    <!-- Số liệu tổng -->
    <div class="so-lieu">
        <div class="o-so-lieu"><b><asp:Literal ID="litTongDoanhThu" runat="server" /></b>tổng doanh thu</div>
        <div class="o-so-lieu"><b><asp:Literal ID="litSoDonHoanThanh" runat="server" /></b>đơn đã thanh toán</div>
        <div class="o-so-lieu"><b><asp:Literal ID="litSoDonHuy" runat="server" /></b>đơn bị hủy</div>
    </div>

    <!-- Biểu đồ cột ngang: doanh thu theo sân -->
    <h3>Biểu đồ doanh thu theo sân</h3>
    <asp:Literal ID="litBieuDo" runat="server"></asp:Literal>

    <!-- Kết quả từ thủ tục sp_ThongKeTheoSan -->
    <h3>Thống kê theo sân</h3>
    <asp:GridView ID="gvTheoSan" runat="server" AutoGenerateColumns="true" CssClass="luoi" GridLines="None"
        EmptyDataText="Không có dữ liệu trong khoảng thời gian này."></asp:GridView>

    <!-- Kết quả từ thủ tục sp_ThongKeDoanhThu -->
    <h3>Doanh thu theo tháng</h3>
    <asp:GridView ID="gvDoanhThu" runat="server" AutoGenerateColumns="true" CssClass="luoi" GridLines="None"
        AllowPaging="true" PageSize="15" OnPageIndexChanging="gvDoanhThu_PageIndexChanging"
        EmptyDataText="Không có dữ liệu trong khoảng thời gian này."></asp:GridView>
</asp:Content>