using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using QLSanBong.DAL;

namespace QLSanBong.Admin
{
    public partial class NguoiDung : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) TaiDuLieu();
        }

        private void TaiDuLieu()
        {
            string sql =
                "SELECT nd.MaND, nd.TenDangNhap, nd.HoTen, nd.SoDienThoai, nd.Email, nd.NgayTao, nd.TrangThai, " +
                "       nd.VaiTro AS VaiTroGoc, " +
                "       CASE nd.VaiTro WHEN N'Admin' THEN N'Quản trị' ELSE N'Khách hàng' END AS VaiTro, " +
                "       (SELECT COUNT(*) FROM DatSan ds WHERE ds.MaND = nd.MaND) AS SoDon " +
                "FROM NguoiDung nd WHERE 1 = 1 ";
            List<SqlParameter> ts = new List<SqlParameter>();

            string tuKhoa = txtTuKhoa.Text.Trim();
            if (tuKhoa != "")
            {
                sql += "AND (nd.HoTen LIKE @TuKhoa OR nd.TenDangNhap LIKE @TuKhoa " +
                       "OR nd.SoDienThoai LIKE @TuKhoa OR nd.Email LIKE @TuKhoa) ";
                ts.Add(new SqlParameter("@TuKhoa", "%" + tuKhoa + "%"));
            }
            if (ddlVaiTro.SelectedValue != "")
            {
                sql += "AND nd.VaiTro = @VaiTro ";
                ts.Add(new SqlParameter("@VaiTro", ddlVaiTro.SelectedValue));
            }
            sql += "ORDER BY nd.MaND";

            gvNguoiDung.DataSource = DataProvider.LayBang(sql, ts.ToArray());
            gvNguoiDung.DataBind();
        }

        protected void btnTim_Click(object sender, EventArgs e)
        {
            gvNguoiDung.PageIndex = 0;
            TaiDuLieu();
        }

        protected void btnXoaLoc_Click(object sender, EventArgs e)
        {
            txtTuKhoa.Text = "";
            ddlVaiTro.SelectedIndex = 0;
            gvNguoiDung.PageIndex = 0;
            TaiDuLieu();
        }

        protected void gvNguoiDung_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvNguoiDung.PageIndex = e.NewPageIndex;
            TaiDuLieu();
        }

        // Hiện trạng thái và nút phù hợp; không cho khóa tài khoản Admin
        protected void gvNguoiDung_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            bool hoatDong = Convert.ToBoolean(DataBinder.Eval(e.Row.DataItem, "TrangThai"));
            bool laAdmin = DataBinder.Eval(e.Row.DataItem, "VaiTroGoc").ToString() == "Admin";

            Label lbl = (Label)e.Row.FindControl("lblTrangThai");
            lbl.Text = hoatDong ? "Hoạt động" : "Đã khóa";
            lbl.CssClass = hoatDong ? "tt tt-hoatdong" : "tt tt-khoa";

            e.Row.FindControl("btnKhoa").Visible = hoatDong && !laAdmin;
            e.Row.FindControl("btnMoKhoa").Visible = !hoatDong;
        }

        protected void gvNguoiDung_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Khoa" && e.CommandName != "MoKhoa") return;

            int maND = Convert.ToInt32(e.CommandArgument);
            int trangThaiMoi = e.CommandName == "Khoa" ? 0 : 1;

            int n = DataProvider.ThucThi(
                "UPDATE NguoiDung SET TrangThai = @TrangThai WHERE MaND = @MaND AND VaiTro <> N'Admin'",
                new SqlParameter("@TrangThai", trangThaiMoi),
                new SqlParameter("@MaND", maND));

            lblThongBao.CssClass = n > 0 ? "thong-bao" : "loi";
            lblThongBao.Text = n == 0 ? "Không thể thay đổi tài khoản này."
                             : (trangThaiMoi == 0 ? "Đã khóa tài khoản #" : "Đã mở khóa tài khoản #") + maND + ".";
            TaiDuLieu();
        }
    }
}