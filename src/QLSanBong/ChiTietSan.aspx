<%@ Page Title="Chi tiết sân" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ChiTietSan.aspx.cs" Inherits="QLSanBong.ChiTietSan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <!-- Khi không tìm thấy sân -->
    <asp:Panel ID="pnlKhongCo" runat="server" Visible="false">
        <h2>Không tìm thấy sân</h2>
        <p>Sân bạn tìm không tồn tại hoặc đang bảo trì. <a href="DanhSachSan.aspx">Quay lại danh sách sân</a></p>
    </asp:Panel>

    <!-- Thông tin sân -->
    <asp:Panel ID="pnlChiTiet" runat="server">
        <p><a href="DanhSachSan.aspx">&larr; Danh sách sân</a></p>
        <div style="display:flex; gap:24px; flex-wrap:wrap">
            <div class="the-san" style="width:380px">
                <div class="anh-san" style="height:240px">
                    <span>⚽</span>
                    <asp:Image ID="imgSan" runat="server" Height="240px" onerror="this.style.display='none'" />
                </div>
            </div>
            <div style="flex:1; min-width:280px">
                <h2 style="margin-top:0"><asp:Literal ID="litTenSan" runat="server" /></h2>
                <span class="nhan"><asp:Literal ID="litLoaiSan" runat="server" /></span>
                <p><asp:Literal ID="litMoTa" runat="server" /></p>
                <p>Mỗi lượt đặt: <b>90 phút</b>. Giá cuối tuần áp dụng cho <b>thứ Bảy và Chủ nhật</b>.</p>
                <asp:HyperLink ID="lnkDatSan" runat="server" CssClass="nut"
                    style="text-decoration:none; display:inline-block">Đặt sân này</asp:HyperLink>
            </div>
        </div>

        <h3>Bảng giá theo khung giờ</h3>
        <asp:GridView ID="gvBangGia" runat="server" AutoGenerateColumns="false" CssClass="luoi" GridLines="None">
            <Columns>
                <asp:BoundField DataField="KhungGio" HeaderText="Khung giờ" />
                <asp:BoundField DataField="GiaThuong" HeaderText="Ngày thường (T2 - T6)" DataFormatString="{0:N0} đ" />
                <asp:BoundField DataField="GiaCuoiTuan" HeaderText="Cuối tuần (T7 - CN)" DataFormatString="{0:N0} đ" />
            </Columns>
        </asp:GridView>
    </asp:Panel>
</asp:Content>