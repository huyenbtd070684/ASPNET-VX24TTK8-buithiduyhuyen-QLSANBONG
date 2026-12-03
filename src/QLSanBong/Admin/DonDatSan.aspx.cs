using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using QLSanBong.DAL;

namespace QLSanBong.Admin
{
    public partial class DonDatSan : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            // Cho phép lọc sẵn qua QueryString, ví dụ: DonDatSan.aspx?trangthai=Chờ xác nhận
            string tt = Request.QueryString["trangthai"];
            if (tt != null && ddlTrangThai.Items.FindByValue(tt) != null)
                ddlTrangThai.SelectedValue = tt;

            TaiDuLieu();
        }

        private void TaiDuLieu()
        {
            string sql =
                "SELECT ds.MaDatSan, nd.HoTen, nd.SoDienThoai, s.TenSan, ds.NgayDa, " +
                "       CONVERT(VARCHAR(5), kg.GioBatDau, 108) + ' - ' + CONVERT(VARCHAR(5), kg.GioKetThuc, 108) AS KhungGio, " +
                "       ds.TongTien, ds.TrangThai, ds.GhiChu " +
                "FROM DatSan ds " +
                "JOIN NguoiDung nd ON nd.MaND = ds.MaND " +
                "JOIN San s ON s.MaSan = ds.MaSan " +
                "JOIN KhungGio kg ON kg.MaKhungGio = ds.MaKhungGio " +
                "WHERE 1 = 1 ";
            List<SqlParameter> ts = new List<SqlParameter>();

            if (ddlTrangThai.SelectedValue != "")
            {
                sql += "AND ds.TrangThai = @TrangThai ";
                ts.Add(new SqlParameter("@TrangThai", ddlTrangThai.SelectedValue));
            }
            DateTime d;
            if (DateTime.TryParse(txtTuNgay.Text, out d))
            {
                sql += "AND ds.NgayDa >= @TuNgay ";
                ts.Add(new SqlParameter("@TuNgay", System.Data.SqlDbType.Date) { Value = d });
            }
            if (DateTime.TryParse(txtDenNgay.Text, out d))
            {
                sql += "AND ds.NgayDa <= @DenNgay ";
                ts.Add(new SqlParameter("@DenNgay", System.Data.SqlDbType.Date) { Value = d });
            }
            if (txtKhach.Text.Trim() != "")
            {
                sql += "AND (nd.HoTen LIKE @Khach OR nd.SoDienThoai LIKE @Khach) ";
                ts.Add(new SqlParameter("@Khach", "%" + txtKhach.Text.Trim() + "%"));
            }
            sql += "ORDER BY ds.NgayDa DESC, kg.GioBatDau DESC";

            gvDon.DataSource = DataProvider.LayBang(sql, ts.ToArray());
            gvDon.DataBind();
        }

        protected void btnLoc_Click(object sender, EventArgs e)
        {
            gvDon.PageIndex = 0;
            TaiDuLieu();
        }

        protected void btnXoaLoc_Click(object sender, EventArgs e)
        {
            ddlTrangThai.SelectedIndex = 0;
            txtTuNgay.Text = txtDenNgay.Text = txtKhach.Text = "";
            gvDon.PageIndex = 0;
            TaiDuLieu();
        }

        protected void gvDon_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvDon.PageIndex = e.NewPageIndex;
            TaiDuLieu();
        }

        // Tô màu trạng thái và chỉ hiện nút phù hợp với từng trạng thái
        protected void gvDon_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            string tt = DataBinder.Eval(e.Row.DataItem, "TrangThai").ToString();
            Label lbl = (Label)e.Row.FindControl("lblTrangThai");
            switch (tt)
            {
                case "Chờ xác nhận": lbl.CssClass = "tt tt-cho"; break;
                case "Đã xác nhận": lbl.CssClass = "tt tt-xacnhan"; break;
                case "Hoàn thành": lbl.CssClass = "tt tt-hoanthanh"; break;
                default: lbl.CssClass = "tt tt-huy"; break;
            }

            e.Row.FindControl("pnlCho").Visible = (tt == "Chờ xác nhận");
            e.Row.FindControl("pnlThanhToan").Visible = (tt == "Đã xác nhận");
            e.Row.FindControl("btnTuChoi").Visible = (tt == "Chờ xác nhận" || tt == "Đã xác nhận");
        }

        protected void gvDon_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "XacNhan" && e.CommandName != "TuChoi" && e.CommandName != "ThanhToan")
                return;

            int ma = Convert.ToInt32(e.CommandArgument);
            try
            {
                if (e.CommandName == "XacNhan")
                {
                    int n = DataProvider.ThucThi(
                        "UPDATE DatSan SET TrangThai = N'Đã xác nhận' " +
                        "WHERE MaDatSan = @Ma AND TrangThai = N'Chờ xác nhận'",
                        new SqlParameter("@Ma", ma));
                    BaoKetQua(n > 0, "Đã xác nhận đơn #" + ma + ".", "Đơn #" + ma + " không còn ở trạng thái Chờ xác nhận.");
                }
                else if (e.CommandName == "TuChoi")
                {
                    int n = DataProvider.ThucThi(
                        "UPDATE DatSan SET TrangThai = N'Đã hủy' " +
                        "WHERE MaDatSan = @Ma AND TrangThai IN (N'Chờ xác nhận', N'Đã xác nhận')",
                        new SqlParameter("@Ma", ma));
                    BaoKetQua(n > 0, "Đã hủy đơn #" + ma + ".", "Không thể hủy đơn #" + ma + ".");
                }
                else // ThanhToan
                {
                    // Lấy phương thức thanh toán trong đúng dòng vừa bấm
                    GridViewRow dong = (GridViewRow)((Control)e.CommandSource).NamingContainer;
                    DropDownList ddl = (DropDownList)dong.FindControl("ddlPhuongThuc");

                    DataProvider.ThucThi("sp_XacNhanThanhToan",
                        new SqlParameter("@MaDatSan", ma),
                        new SqlParameter("@PhuongThuc", ddl.SelectedValue));
                    BaoKetQua(true, "Đã thanh toán đơn #" + ma + " (" + ddl.SelectedValue + "). Đơn chuyển sang Hoàn thành.", "");
                }
            }
            catch (SqlException ex)
            {
                BaoKetQua(false, "", ex.Number >= 50000 ? ex.Message : "Có lỗi: " + ex.Message);
            }
            TaiDuLieu();
        }

        private void BaoKetQua(bool thanhCong, string thongBaoDung, string thongBaoLoi)
        {
            lblThongBao.CssClass = thanhCong ? "thong-bao" : "loi";
            lblThongBao.Text = thanhCong ? thongBaoDung : thongBaoLoi;
        }
    }
}