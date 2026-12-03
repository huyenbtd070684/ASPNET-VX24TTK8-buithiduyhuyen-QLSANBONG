<%@ Page Title="Lịch sử đặt sân" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="LichSuDatSan.aspx.cs" Inherits="QLSanBong.LichSuDatSan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .tt { padding: 2px 10px; border-radius: 12px; font-size: 13px; font-weight: 600; white-space: nowrap; }
        .tt-cho { background: #fff4d6; color: #a06a00; }
        .tt-xacnhan { background: #e0efff; color: #1d5fa8; }
        .tt-hoanthanh { background: #e3f4e8; color: #1b7f3b; }
        .tt-huy { background: #f3f3f3; color: #888; }
        .dong-moi td { background: #fffbe6 !important; }
        .nut-huy { color: #c62828; font-weight: 600; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <h2>Lịch sử đặt sân</h2>

    <asp:Label ID="lblThongBao" runat="server" CssClass="thong-bao"></asp:Label>

    <div class="thanh-tim">
        Trạng thái:
        <asp:DropDownList ID="ddlTrangThai" runat="server" CssClass="o-nhap" Width="180px"
            AutoPostBack="true" OnSelectedIndexChanged="ddlTrangThai_SelectedIndexChanged">
            <asp:ListItem Value="">-- Tất cả --</asp:ListItem>
            <asp:ListItem>Chờ xác nhận</asp:ListItem>
            <asp:ListItem>Đã xác nhận</asp:ListItem>
            <asp:ListItem>Hoàn thành</asp:ListItem>
            <asp:ListItem>Đã hủy</asp:ListItem>
        </asp:DropDownList>
        &nbsp; <a href="TraCuu.aspx">+ Đặt sân mới</a>
    </div>

    <asp:GridView ID="gvDatSan" runat="server" AutoGenerateColumns="false" CssClass="luoi" GridLines="None"
        DataKeyNames="MaDatSan" AllowPaging="true" PageSize="10"
        OnPageIndexChanging="gvDatSan_PageIndexChanging"
        OnRowCommand="gvDatSan_RowCommand" OnRowDataBound="gvDatSan_RowDataBound"
        EmptyDataText="Bạn chưa có đơn đặt sân nào.">
        <Columns>
            <asp:BoundField DataField="MaDatSan" HeaderText="Mã đơn" />
            <asp:BoundField DataField="TenSan" HeaderText="Sân" />
            <asp:BoundField DataField="NgayDa" HeaderText="Ngày đá" DataFormatString="{0:dd/MM/yyyy}" />
            <asp:BoundField DataField="KhungGio" HeaderText="Khung giờ" />
            <asp:BoundField DataField="TongTien" HeaderText="Tổng tiền" DataFormatString="{0:N0} đ" />
            <asp:TemplateField HeaderText="Trạng thái">
                <ItemTemplate>
                    <asp:Label ID="lblTrangThai" runat="server" Text='<%# Eval("TrangThai") %>' CssClass="tt"></asp:Label>
                </ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="NgayDat" HeaderText="Ngày đặt" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
            <asp:BoundField DataField="GhiChu" HeaderText="Ghi chú" />
            <asp:TemplateField HeaderText="">
                <ItemTemplate>
                    <asp:LinkButton ID="lnkHuy" runat="server" CssClass="nut-huy"
                        CommandName="Huy" CommandArgument='<%# Eval("MaDatSan") %>'
                        OnClientClick="return confirm('Bạn chắc chắn muốn hủy đơn này?');">Hủy</asp:LinkButton>
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>
</asp:Content>