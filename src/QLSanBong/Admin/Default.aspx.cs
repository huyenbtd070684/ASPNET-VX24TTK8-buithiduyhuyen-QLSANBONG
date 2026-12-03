using System;
using System.Web.UI;
using QLSanBong.DAL;

namespace QLSanBong.Admin
{
    public partial class Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            litChoXacNhan.Text = DataProvider.LayGiaTri(
                "SELECT COUNT(*) FROM DatSan WHERE TrangThai = N'Chờ xác nhận'").ToString();

            litHomNay.Text = DataProvider.LayGiaTri(
                "SELECT COUNT(*) FROM DatSan WHERE NgayDa = CAST(GETDATE() AS DATE) AND TrangThai <> N'Đã hủy'").ToString();

            object doanhThu = DataProvider.LayGiaTri(
                "SELECT ISNULL(SUM(SoTien), 0) FROM ThanhToan " +
                "WHERE YEAR(NgayThanhToan) = YEAR(GETDATE()) AND MONTH(NgayThanhToan) = MONTH(GETDATE())");
            litDoanhThuThang.Text = Convert.ToDecimal(doanhThu).ToString("N0") + " đ";

            litKhachHang.Text = DataProvider.LayGiaTri(
                "SELECT COUNT(*) FROM NguoiDung WHERE VaiTro = N'KhachHang'").ToString();

            gvChoXacNhan.DataSource = DataProvider.LayBang(
                "SELECT TOP 10 ds.MaDatSan, nd.HoTen, nd.SoDienThoai, s.TenSan, ds.NgayDa, " +
                "       CONVERT(VARCHAR(5), kg.GioBatDau, 108) + ' - ' + CONVERT(VARCHAR(5), kg.GioKetThuc, 108) AS KhungGio, " +
                "       ds.TongTien " +
                "FROM DatSan ds " +
                "JOIN NguoiDung nd ON nd.MaND = ds.MaND " +
                "JOIN San s ON s.MaSan = ds.MaSan " +
                "JOIN KhungGio kg ON kg.MaKhungGio = ds.MaKhungGio " +
                "WHERE ds.TrangThai = N'Chờ xác nhận' " +
                "ORDER BY ds.NgayDa, kg.GioBatDau");
            gvChoXacNhan.DataBind();
        }
    }
}