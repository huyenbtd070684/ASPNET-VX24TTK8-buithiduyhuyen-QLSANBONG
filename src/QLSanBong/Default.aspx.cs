using System;
using System.Web.UI;
using QLSanBong.DAL;

namespace QLSanBong
{
    public partial class Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Số liệu nhanh
                litSoSan.Text = DataProvider.LayGiaTri(
                    "SELECT COUNT(*) FROM San WHERE TrangThai = N'Hoạt động'").ToString();
                litSoKhungGio.Text = DataProvider.LayGiaTri(
                    "SELECT COUNT(*) FROM KhungGio").ToString();
                litSoKhach.Text = DataProvider.LayGiaTri(
                    "SELECT COUNT(*) FROM NguoiDung WHERE VaiTro = N'KhachHang'").ToString();

                // Danh sách sân kèm loại sân và giá thấp nhất
                string sql =
                    "SELECT s.MaSan, s.TenSan, s.MoTa, s.HinhAnh, l.TenLoai, " +
                    "       (SELECT MIN(b.DonGia) FROM BangGia b WHERE b.MaLoai = s.MaLoai) AS GiaTu " +
                    "FROM San s JOIN LoaiSan l ON s.MaLoai = l.MaLoai " +
                    "WHERE s.TrangThai = N'Hoạt động' " +
                    "ORDER BY s.TenSan";
                dlSan.DataSource = DataProvider.LayBang(sql);
                dlSan.DataBind();
            }
        }
    }
}