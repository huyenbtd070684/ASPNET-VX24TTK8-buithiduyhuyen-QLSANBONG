<%@ Page Title="Danh sách sân" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DanhSachSan.aspx.cs" Inherits="QLSanBong.DanhSachSan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Danh sách sân</h2>

    <!-- Thanh tìm kiếm -->
    <asp:Panel ID="pnlTimKiem" runat="server" CssClass="thanh-tim" DefaultButton="btnTim">
        Từ khóa:
        <asp:TextBox ID="txtTuKhoa" runat="server" CssClass="o-nhap" placeholder="Tên sân hoặc mô tả, ví dụ: LED, mái che..."></asp:TextBox>
        &nbsp; Loại sân:
        <asp:DropDownList ID="ddlLoaiSan" runat="server" CssClass="o-nhap" Width="160px"></asp:DropDownList>
        &nbsp;
        <asp:Button ID="btnTim" runat="server" Text="Tìm kiếm" CssClass="nut" OnClick="btnTim_Click" />
        <asp:Button ID="btnXoaLoc" runat="server" Text="Xóa lọc" CssClass="nut" OnClick="btnXoaLoc_Click" />
    </asp:Panel>

    <p><asp:Label ID="lblKetQua" runat="server" CssClass="thong-bao"></asp:Label></p>

    <!-- Danh sách sân -->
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