using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using QLSanBong.DAL;

namespace QLSanBong
{
    public partial class LichSuDatSan : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Bắt buộc đăng nhập
            if (Session["MaND"] == null)
            {
                Response.Redirect("~/DangNhap.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl));
                return;
            }
            if (IsPostBack) return;

            // Vừa đặt sân xong (QueryString ?moi=mã đơn)
            int moi;
            if (int.TryParse(Request.QueryString["moi"], out moi))
            {
                lblThongBao.CssClass = "thong-bao";
                lblThongBao.Text = "Đặt sân thành công! Mã đơn của bạn là #" + moi +
                                   ". Vui lòng chờ quản trị viên xác nhận.";
            }
            TaiDuLieu();
        }

        private void TaiDuLieu()
        {
            string sql =
                "SELECT ds.MaDatSan, s.TenSan, ds.NgayDa, " +
                "       CONVERT(VARCHAR(5), kg.GioBatDau, 108) + ' - ' + CONVERT(VARCHAR(5), kg.GioKetThuc, 108) AS KhungGio, " +
                "       ds.TongTien, ds.TrangThai, ds.NgayDat, ds.GhiChu " +
                "FROM DatSan ds " +
                "JOIN San s ON s.MaSan = ds.MaSan " +
                "JOIN KhungGio kg ON kg.MaKhungGio = ds.MaKhungGio " +
                "WHERE ds.MaND = @MaND ";
            List<SqlParameter> ts = new List<SqlParameter>();
            ts.Add(new SqlParameter("@MaND", Convert.ToInt32(Session["MaND"])));

            if (ddlTrangThai.SelectedValue != "")
            {
                sql += "AND ds.TrangThai = @TrangThai ";
                ts.Add(new SqlParameter("@TrangThai", ddlTrangThai.SelectedValue));
            }
            sql += "ORDER BY ds.NgayDat DESC";

            gvDatSan.DataSource = DataProvider.LayBang(sql, ts.ToArray());
            gvDatSan.DataBind();
        }

        protected void ddlTrangThai_SelectedIndexChanged(object sender, EventArgs e)
        {
            gvDatSan.PageIndex = 0;
            TaiDuLieu();
        }

        protected void gvDatSan_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvDatSan.PageIndex = e.NewPageIndex;
            TaiDuLieu();
        }

        // Tô màu trạng thái, ẩn nút Hủy với đơn không hủy được, làm nổi bật đơn mới
        protected void gvDatSan_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            string trangThai = DataBinder.Eval(e.Row.DataItem, "TrangThai").ToString();
            Label lbl = (Label)e.Row.FindControl("lblTrangThai");
            switch (trangThai)
            {
                case "Chờ xác nhận": lbl.CssClass = "tt tt-cho"; break;
                case "Đã xác nhận": lbl.CssClass = "tt tt-xacnhan"; break;
                case "Hoàn thành": lbl.CssClass = "tt tt-hoanthanh"; break;
                default: lbl.CssClass = "tt tt-huy"; break;
            }

            LinkButton lnkHuy = (LinkButton)e.Row.FindControl("lnkHuy");
            lnkHuy.Visible = (trangThai == "Chờ xác nhận" || trangThai == "Đã xác nhận");

            if (DataBinder.Eval(e.Row.DataItem, "MaDatSan").ToString() == Request.QueryString["moi"])
                e.Row.CssClass = "dong-moi";
        }

        // Bấm "Hủy": gọi thủ tục sp_HuyDatSan
        protected void gvDatSan_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Huy") return;

            int maDatSan = Convert.ToInt32(e.CommandArgument);
            try
            {
                DataProvider.ThucThi("sp_HuyDatSan",
                    new SqlParameter("@MaDatSan", maDatSan),
                    new SqlParameter("@MaND", Convert.ToInt32(Session["MaND"])));
                lblThongBao.CssClass = "thong-bao";
                lblThongBao.Text = "Đã hủy đơn #" + maDatSan + ".";
            }
            catch (SqlException ex)
            {
                lblThongBao.CssClass = "loi";
                lblThongBao.Text = ex.Number >= 50000 ? ex.Message : "Có lỗi khi hủy đơn: " + ex.Message;
            }
            TaiDuLieu();
        }
    }
}