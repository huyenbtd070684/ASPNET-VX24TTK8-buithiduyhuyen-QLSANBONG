<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="QLSanBong.Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <!-- Banner giới thiệu -->
    <div class="banner">
        <h1>Đặt sân bóng đá mini nhanh chóng</h1>
        <p>GreenField có 6 sân cỏ nhân tạo, mở cửa từ 06:00 đến 23:00 mỗi ngày. Tra cứu giờ trống và đặt sân chỉ trong vài bước.</p>
        <a class="nut-trang" href="TraCuu.aspx">Tra cứu giờ trống</a>
    </div>

    <!-- Số liệu nhanh -->
    <div class="so-lieu">
        <div class="o-so-lieu"><b><asp:Literal ID="litSoSan" runat="server" /></b>sân bóng</div>
        <div class="o-so-lieu"><b><asp:Literal ID="litSoKhungGio" runat="server" /></b>khung giờ mỗi ngày</div>
        <div class="o-so-lieu"><b><asp:Literal ID="litSoKhach" runat="server" /></b>khách hàng</div>
    </div>

    <!-- Danh sách sân -->
    <h2>Sân của chúng tôi</h2>
    <asp:DataList ID="dlSan" runat="server" RepeatColumns="3" RepeatDirection="Horizontal" ItemStyle-VerticalAlign="Top">
        <ItemTemplate>
            <div class="the-san">
                <div class="anh-san">
                    <span>⚽</span>
                    <img src='<%# ResolveUrl("~/Images/" + Eval("HinhAnh")) %>' alt='<%# Eval("TenSan") %>'
                         onerror="this.style.display='none'" />
                </div>
                <div class="noi-dung-the">
                    <h3><%# Eval("TenSan") %></h3>
                    <span class="nhan"><%# Eval("TenLoai") %></span>
                    <p><%# Eval("MoTa") %></p>
                    <p>Giá từ: <span class="gia"><%# Eval("GiaTu", "{0:N0}") %> đ</span> / 90 phút</p>
                    <a class="nut" href='<%# "ChiTietSan.aspx?MaSan=" + Eval("MaSan") %>'
                       style="text-decoration:none; display:inline-block">Xem chi tiết</a>
                </div>
            </div>
        </ItemTemplate>
    </asp:DataList>
</asp:Content>