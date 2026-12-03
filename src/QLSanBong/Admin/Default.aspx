<%@ Page Title="Tổng quan" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="QLSanBong.Admin.Default" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2 style="margin-top:0">Tổng quan</h2>

    <div class="so-lieu">
        <div class="o-so-lieu"><b><asp:Literal ID="litChoXacNhan" runat="server" /></b>đơn chờ xác nhận</div>
        <div class="o-so-lieu"><b><asp:Literal ID="litHomNay" runat="server" /></b>trận đá hôm nay</div>
        <div class="o-so-lieu"><b><asp:Literal ID="litDoanhThuThang" runat="server" /></b>doanh thu tháng này</div>
        <div class="o-so-lieu"><b><asp:Literal ID="litKhachHang" runat="server" /></b>khách hàng</div>
    </div>

    <h3>Đơn đang chờ xác nhận</h3>
    <asp:GridView ID="gvChoXacNhan" runat="server" AutoGenerateColumns="false" CssClass="luoi" GridLines="None"
        EmptyDataText="Không có đơn nào đang chờ xác nhận.">
        <Columns>
            <asp:BoundField DataField="MaDatSan" HeaderText="Mã đơn" />
            <asp:BoundField DataField="HoTen" HeaderText="Khách hàng" />
            <asp:BoundField DataField="SoDienThoai" HeaderText="Điện thoại" />
            <asp:BoundField DataField="TenSan" HeaderText="Sân" />
            <asp:BoundField DataField="NgayDa" HeaderText="Ngày đá" DataFormatString="{0:dd/MM/yyyy}" />
            <asp:BoundField DataField="KhungGio" HeaderText="Khung giờ" />
            <asp:BoundField DataField="TongTien" HeaderText="Tổng tiền" DataFormatString="{0:N0} đ" />
        </Columns>
    </asp:GridView>
    <p><a href="DonDatSan.aspx">Xem và xử lý tất cả đơn đặt sân &rarr;</a></p>
</asp:Content>