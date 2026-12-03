using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using QLSanBong.DAL;

namespace QLSanBong
{
    public partial class ChiTietSan : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            // Lấy mã sân từ QueryString: ChiTietSan.aspx?MaSan=1
            int maSan;
            if (!int.TryParse(Request.QueryString["MaSan"], out maSan))
            {
                HienKhongCo();
                return;
            }

            DataTable dt = DataProvider.LayBang(
                "SELECT s.MaSan, s.TenSan, s.MoTa, s.HinhAnh, s.MaLoai, l.TenLoai " +
                "FROM San s JOIN LoaiSan l ON s.MaLoai = l.MaLoai " +
                "WHERE s.MaSan = @MaSan AND s.TrangThai = N'Hoạt động'",
                new SqlParameter("@MaSan", maSan));
            if (dt.Rows.Count == 0)
            {
                HienKhongCo();
                return;
            }

            DataRow r = dt.Rows[0];
            Title = r["TenSan"].ToString();
            litTenSan.Text = Server.HtmlEncode(r["TenSan"].ToString());
            litLoaiSan.Text = Server.HtmlEncode(r["TenLoai"].ToString());
            litMoTa.Text = Server.HtmlEncode(r["MoTa"].ToString());
            imgSan.ImageUrl = "~/Images/" + r["HinhAnh"];
            imgSan.AlternateText = r["TenSan"].ToString();
            lnkDatSan.NavigateUrl = "~/DatSan.aspx?MaSan=" + maSan;

            // Bảng giá: mỗi khung giờ một dòng, cột giá ngày thường và cuối tuần
            string sql =
                "SELECT CONVERT(VARCHAR(5), kg.GioBatDau, 108) + ' - ' + CONVERT(VARCHAR(5), kg.GioKetThuc, 108) AS KhungGio, " +
                "       MAX(CASE WHEN bg.LoaiNgay = N'Ngày thường' THEN bg.DonGia END) AS GiaThuong, " +
                "       MAX(CASE WHEN bg.LoaiNgay = N'Cuối tuần'  THEN bg.DonGia END) AS GiaCuoiTuan " +
                "FROM KhungGio kg JOIN BangGia bg ON bg.MaKhungGio = kg.MaKhungGio " +
                "WHERE bg.MaLoai = @MaLoai " +
                "GROUP BY kg.MaKhungGio, kg.GioBatDau, kg.GioKetThuc " +
                "ORDER BY kg.GioBatDau";
            gvBangGia.DataSource = DataProvider.LayBang(sql, new SqlParameter("@MaLoai", r["MaLoai"]));
            gvBangGia.DataBind();
        }

        private void HienKhongCo()
        {
            pnlChiTiet.Visible = false;
            pnlKhongCo.Visible = true;
        }
    }
}