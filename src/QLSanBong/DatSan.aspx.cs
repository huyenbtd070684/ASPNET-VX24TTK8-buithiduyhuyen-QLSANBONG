using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using QLSanBong.DAL;

namespace QLSanBong
{
    public partial class DatSan : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Bắt buộc đăng nhập: chưa đăng nhập thì chuyển sang trang Đăng nhập,
            // kèm ReturnUrl để đăng nhập xong quay lại đúng trang này
            if (Session["MaND"] == null)
            {
                Response.Redirect("~/DangNhap.aspx?ReturnUrl=" + Server.UrlEncode(Request.RawUrl));
                return;
            }
            if (IsPostBack) return;

            litHoTen.Text = Server.HtmlEncode(Session["HoTen"].ToString());

            // Danh sách sân
            ddlSan.DataSource = DataProvider.LayBang(
                "SELECT s.MaSan, s.TenSan + N' (' + l.TenLoai + N')' AS TenHienThi " +
                "FROM San s JOIN LoaiSan l ON s.MaLoai = l.MaLoai " +
                "WHERE s.TrangThai = N'Hoạt động' ORDER BY s.TenSan");
            ddlSan.DataTextField = "TenHienThi";
            ddlSan.DataValueField = "MaSan";
            ddlSan.DataBind();
            ddlSan.Items.Insert(0, new ListItem("-- Chọn sân --", ""));

            // Danh sách khung giờ
            ddlKhungGio.DataSource = DataProvider.LayBang(
                "SELECT MaKhungGio, CONVERT(VARCHAR(5), GioBatDau, 108) + ' - ' + CONVERT(VARCHAR(5), GioKetThuc, 108) AS TenKhungGio " +
                "FROM KhungGio ORDER BY GioBatDau");
            ddlKhungGio.DataTextField = "TenKhungGio";
            ddlKhungGio.DataValueField = "MaKhungGio";
            ddlKhungGio.DataBind();
            ddlKhungGio.Items.Insert(0, new ListItem("-- Chọn khung giờ --", ""));

            // Không cho chọn ngày đã qua trên lịch
            txtNgay.Attributes["min"] = DateTime.Today.ToString("yyyy-MM-dd");

            // Nhận giá trị chọn sẵn từ QueryString: DatSan.aspx?MaSan=1&MaKhungGio=3&Ngay=2026-12-05
            ChonSan(ddlSan, Request.QueryString["MaSan"]);
            ChonSan(ddlKhungGio, Request.QueryString["MaKhungGio"]);
            DateTime ngay;
            txtNgay.Text = DateTime.TryParse(Request.QueryString["Ngay"], out ngay)
                ? ngay.ToString("yyyy-MM-dd")
                : DateTime.Today.ToString("yyyy-MM-dd");

            CapNhatGia(null, EventArgs.Empty);
        }

        private void ChonSan(DropDownList ddl, string giaTri)
        {
            if (giaTri != null && ddl.Items.FindByValue(giaTri) != null)
                ddl.SelectedValue = giaTri;
        }

        // Tính giá tạm tính mỗi khi đổi sân, ngày hoặc khung giờ
        protected void CapNhatGia(object sender, EventArgs e)
        {
            lblGia.Text = "";
            lblThongBao.Text = "";
            DateTime ngay;
            if (ddlSan.SelectedValue == "" || ddlKhungGio.SelectedValue == "" ||
                !DateTime.TryParse(txtNgay.Text, out ngay))
                return;

            string loaiNgay = (ngay.DayOfWeek == DayOfWeek.Saturday || ngay.DayOfWeek == DayOfWeek.Sunday)
                ? "Cuối tuần" : "Ngày thường";

            object gia = DataProvider.LayGiaTri(
                "SELECT bg.DonGia FROM BangGia bg JOIN San s ON s.MaLoai = bg.MaLoai " +
                "WHERE s.MaSan = @MaSan AND bg.MaKhungGio = @MaKhungGio AND bg.LoaiNgay = @LoaiNgay",
                new SqlParameter("@MaSan", int.Parse(ddlSan.SelectedValue)),
                new SqlParameter("@MaKhungGio", int.Parse(ddlKhungGio.SelectedValue)),
                new SqlParameter("@LoaiNgay", loaiNgay));
            if (gia != null && gia != DBNull.Value)
                lblGia.Text = Convert.ToDecimal(gia).ToString("N0") + " đ (" + loaiNgay + ")";

            // Báo trước nếu ô này đã có người đặt
            object dem = DataProvider.LayGiaTri(
                "SELECT COUNT(*) FROM DatSan WHERE MaSan = @MaSan AND MaKhungGio = @MaKhungGio " +
                "AND NgayDa = @NgayDa AND TrangThai <> N'Đã hủy'",
                new SqlParameter("@MaSan", int.Parse(ddlSan.SelectedValue)),
                new SqlParameter("@MaKhungGio", int.Parse(ddlKhungGio.SelectedValue)),
                new SqlParameter("@NgayDa", SqlDbType.Date) { Value = ngay });
            if (Convert.ToInt32(dem) > 0)
                lblThongBao.Text = "Khung giờ này đã có người đặt, vui lòng chọn khung giờ hoặc sân khác.";
        }

        protected void btnDatSan_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;

            DateTime ngay;
            if (!DateTime.TryParse(txtNgay.Text, out ngay))
            {
                lblThongBao.Text = "Ngày không hợp lệ.";
                return;
            }

            // Tham số OUTPUT nhận mã đơn vừa tạo
            SqlParameter pMaDatSan = new SqlParameter("@MaDatSan", SqlDbType.Int);
            pMaDatSan.Direction = ParameterDirection.Output;

            int maDatSan;
            try
            {
                // Gọi thủ tục sp_DatSan (transaction + khóa UPDLOCK HOLDLOCK chống đặt trùng)
                DataProvider.ThucThi("sp_DatSan",
                    new SqlParameter("@MaND", Convert.ToInt32(Session["MaND"])),
                    new SqlParameter("@MaSan", int.Parse(ddlSan.SelectedValue)),
                    new SqlParameter("@MaKhungGio", int.Parse(ddlKhungGio.SelectedValue)),
                    new SqlParameter("@NgayDa", SqlDbType.Date) { Value = ngay },
                    new SqlParameter("@GhiChu", txtGhiChu.Text.Trim() == ""
                                                ? (object)DBNull.Value : txtGhiChu.Text.Trim()),
                    pMaDatSan);
                maDatSan = Convert.ToInt32(pMaDatSan.Value);
            }
            catch (SqlException ex)
            {
                // Lỗi nghiệp vụ do thủ tục báo (50001 - 50005) thì hiện nguyên câu tiếng Việt
                lblThongBao.Text = ex.Number >= 50000 ? ex.Message : "Có lỗi khi đặt sân: " + ex.Message;
                return;
            }

            // Thành công: chuyển sang Lịch sử đặt sân, đánh dấu đơn mới
            Response.Redirect("~/LichSuDatSan.aspx?moi=" + maDatSan);
        }
    }
}