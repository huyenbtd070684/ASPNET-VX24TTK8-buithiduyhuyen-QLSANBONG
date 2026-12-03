<%@ Page Title="Đơn đặt sân" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="DonDatSan.aspx.cs" Inherits="QLSanBong.Admin.DonDatSan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .tt { padding: 2px 10px; border-radius: 12px; font-size: 13px; font-weight: 600; white-space: nowrap; }
        .tt-cho { background: #fff4d6; color: #a06a00; }
        .tt-xacnhan { background: #e0efff; color: #1d5fa8; }
        .tt-hoanthanh { background: #e3f4e8; color: #1b7f3b; }
        .tt-huy { background: #f3f3f3; color: #888; }
        .nut-do { background: #c62828; }
        .nut-xanh-duong { background: #1d5fa8; }
        .luoi td { font-size: 14px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2 style="margin-top:0">Đơn đặt sân</h2>

    <asp:Panel ID="pnlLoc" runat="server" CssClass="thanh-tim" DefaultButton="btnLoc">
        Trạng thái:
        <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-nhap" Width="150px">
            <asp:ListItem Value="">-- Tất cả --</asp:ListItem>
            <asp:ListItem>Chờ xác nhận</asp:ListItem>
            <asp:ListItem>Đã xác nhận</asp:ListItem>
            <asp:ListItem>Hoàn thành</asp:ListItem>
            <asp:ListItem>Đã hủy</asp:ListItem>
        </asp:DropDownList>
        &nbsp; Ngày đá từ:
        <asp:TextBox ID="txtTuNgay" runat="server" TextMode="Date" CssClass="o-nhap" Width="150px"></asp:TextBox>
        đến:
        <asp:TextBox ID="txtDenNgay" runat="server" TextMode="Date" CssClass="o-nhap" Width="150px"></asp:TextBox>
        <br /><br />
        Khách hàng:
        <asp:TextBox ID="txtKhach" runat="server" CssClass="o-nhap" placeholder="Tên hoặc số điện thoại"></asp:TextBox>
        &nbsp;
        <asp:Button ID="btnLoc" runat="server" Text="Lọc" CssClass="nut" OnClick="btnLoc_Click" />
        <asp:Button ID="btnXoaLoc" runat="server" Text="Xóa lọc" CssClass="nut" OnClick="btnXoaLoc_Click" />
    </asp:Panel>

    <p><asp:Label ID="lblThongBao" runat="server" CssClass="thong-bao"></asp:Label></p>

    <asp:GridView ID="gvDon" runat="server" AutoGenerateColumns="false" CssClass="luoi" GridLines="None"
        DataKeyNames="MaDatSan" AllowPaging="true" PageSize="15"
        OnPageIndexChanging="gvDon_PageIndexChanging"
        OnRowDataBound="gvDon_RowDataBound" OnRowCommand="gvDon_RowCommand"
        EmptyDataText="Không có đơn nào phù hợp.">
        <Columns>
            <asp:BoundField DataField="MaDatSan" HeaderText="Mã" />
            <asp:BoundField DataField="HoTen" HeaderText="Khách hàng" />
            <asp:BoundField DataField="SoDienThoai" HeaderText="Điện thoại" />
            <asp:BoundField DataField="TenSan" HeaderText="Sân" />
            <asp:BoundField DataField="NgayDa" HeaderText="Ngày đá" DataFormatString="{0:dd/MM/yyyy}" />
            <asp:BoundField DataField="KhungGio" HeaderText="Khung giờ" />
            <asp:BoundField DataField="TongTien" HeaderText="Tổng tiền" DataFormatString="{0:N0} đ" />
            <asp:TemplateField HeaderText="Trạng thái">
                <ItemTemplate>
                    <asp:Label ID="lblTrangThai" runat="server" Text='<%# Eval("TrangThai") %>' CssClass="tt"></asp:Label>
                </ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="GhiChu" HeaderText="Ghi chú" />
            <asp:TemplateField HeaderText="Thao tác">
                <ItemTemplate>
                    <asp:Panel ID="pnlCho" runat="server">
                        <asp:Button ID="btnXacNhan" runat="server" Text="Xác nhận" CssClass="nut"
                            CommandName="XacNhan" CommandArgument='<%# Eval("MaDatSan") %>' />
                    </asp:Panel>
                    <asp:Panel ID="pnlThanhToan" runat="server" Wrap="false">
                        <asp:DropDownList ID="ddlPhuongThuc" runat="server">
                            <asp:ListItem>Tiền mặt</asp:ListItem>
                            <asp:ListItem>Chuyển khoản</asp:ListItem>
                        </asp:DropDownList>
                        <asp:Button ID="btnThanhToan" runat="server" Text="Thanh toán" CssClass="nut nut-xanh-duong"
                            CommandName="ThanhToan" CommandArgument='<%# Eval("MaDatSan") %>' />
                    </asp:Panel>
                    <asp:Button ID="btnTuChoi" runat="server" Text="Hủy đơn" CssClass="nut nut-do"
                        CommandName="TuChoi" CommandArgument='<%# Eval("MaDatSan") %>'
                        OnClientClick="return confirm('Hủy đơn này?');" />
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>
</asp:Content>