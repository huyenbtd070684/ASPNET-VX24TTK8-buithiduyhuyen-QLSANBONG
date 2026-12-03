using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;
using QLSanBong.DAL;

namespace QLSanBong.Admin
{
    public partial class QuanLySan : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            ddlLoaiSan.DataSource = DataProvider.LayBang("SELECT MaLoai, TenLoai FROM LoaiSan ORDER BY MaLoai");
            ddlLoaiSan.DataTextField = "TenLoai";
            ddlLoaiSan.DataValueField = "MaLoai";
            ddlLoaiSan.DataBind();

            TaiDanhSach();
        }

        private void TaiDanhSach()
        {
            gvSan.DataSource = DataProvider.LayBang(
                "SELECT s.MaSan, s.TenSan, s.MoTa, s.HinhAnh, s.TrangThai, l.TenLoai " +
                "FROM San s JOIN LoaiSan l ON s.MaLoai = l.MaLoai ORDER BY s.TenSan");
            gvSan.DataBind();
        }

        // Nút Thêm sân / Cập nhật
        protected void btnLuu_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;

            // 1. Xử lý ảnh tải lên (FileUpload)
            string tenAnh = hfHinhAnhCu.Value;            // mặc định giữ ảnh cũ
            if (fuHinhAnh.HasFile)
            {
                string duoi = Path.GetExtension(fuHinhAnh.FileName).ToLower();
                if (duoi != ".jpg" && duoi != ".jpeg" && duoi != ".png")
                {
                    BaoLoi("Chỉ chấp nhận ảnh JPG hoặc PNG.");
                    return;
                }
                if (fuHinhAnh.PostedFile.ContentLength > 2 * 1024 * 1024)
                {
                    BaoLoi("Ảnh quá lớn, tối đa 2 MB.");
                    return;
                }
                string thuMuc = Server.MapPath("~/Images/");
                if (!Directory.Exists(thuMuc)) Directory.CreateDirectory(thuMuc);
                tenAnh = "san-" + DateTime.Now.ToString("yyyyMMddHHmmss") + duoi;
                fuHinhAnh.SaveAs(Path.Combine(thuMuc, tenAnh));
            }

            SqlParameter[] ts =
            {
                new SqlParameter("@TenSan", txtTenSan.Text.Trim()),
                new SqlParameter("@MaLoai", int.Parse(ddlLoaiSan.SelectedValue)),
                new SqlParameter("@MoTa", txtMoTa.Text.Trim()),
                new SqlParameter("@HinhAnh", tenAnh ?? ""),
                new SqlParameter("@TrangThai", ddlTrangThai.SelectedValue),
                new SqlParameter("@MaSan", hfMaSan.Value == "" ? 0 : int.Parse(hfMaSan.Value))
            };

            try
            {
                if (hfMaSan.Value == "")
                {
                    DataProvider.ThucThi(
                        "INSERT INTO San (TenSan, MaLoai, MoTa, HinhAnh, TrangThai) " +
                        "VALUES (@TenSan, @MaLoai, @MoTa, @HinhAnh, @TrangThai)", ts);
                    LamMoiForm();
                    BaoThanhCong("Đã thêm sân mới.");
                }
                else
                {
                    DataProvider.ThucThi(
                        "UPDATE San SET TenSan = @TenSan, MaLoai = @MaLoai, MoTa = @MoTa, " +
                        "HinhAnh = @HinhAnh, TrangThai = @TrangThai WHERE MaSan = @MaSan", ts);
                    LamMoiForm();
                    BaoThanhCong("Đã cập nhật thông tin sân.");
                }
            }
            catch (SqlException ex)
            {
                BaoLoi("Không lưu được: " + ex.Message);
            }
            TaiDanhSach();
        }

        protected void btnHuy_Click(object sender, EventArgs e)
        {
            LamMoiForm();
            lblThongBao.Text = "";
        }

        // Nút Sửa / Xóa trong bảng
        protected void gvSan_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Sua" && e.CommandName != "Xoa") return;
            int maSan = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "Sua")
            {
                DataTable dt = DataProvider.LayBang("SELECT * FROM San WHERE MaSan = @MaSan",
                    new SqlParameter("@MaSan", maSan));
                if (dt.Rows.Count == 0) return;
                DataRow r = dt.Rows[0];

                hfMaSan.Value = maSan.ToString();
                txtTenSan.Text = r["TenSan"].ToString();
                ddlLoaiSan.SelectedValue = r["MaLoai"].ToString();
                txtMoTa.Text = r["MoTa"].ToString();
                if (ddlTrangThai.Items.FindByValue(r["TrangThai"].ToString()) != null)
                    ddlTrangThai.SelectedValue = r["TrangThai"].ToString();
                hfHinhAnhCu.Value = r["HinhAnh"].ToString();
                imgHienTai.ImageUrl = "~/Images/" + r["HinhAnh"];
                imgHienTai.Visible = true;

                litTieuDeForm.Text = "Sửa sân: " + Server.HtmlEncode(r["TenSan"].ToString());
                btnLuu.Text = "Cập nhật";
                lblThongBao.Text = "";
            }
            else // Xoa
            {
                // Sân đã có đơn đặt thì không xóa được (ràng buộc khóa ngoại)
                int soDon = Convert.ToInt32(DataProvider.LayGiaTri(
                    "SELECT COUNT(*) FROM DatSan WHERE MaSan = @MaSan", new SqlParameter("@MaSan", maSan)));
                if (soDon > 0)
                {
                    BaoLoi("Sân này đã có " + soDon + " đơn đặt nên không thể xóa. " +
                           "Hãy bấm Sửa và chuyển trạng thái sang \"Bảo trì\".");
                }
                else
                {
                    DataProvider.ThucThi("DELETE FROM San WHERE MaSan = @MaSan", new SqlParameter("@MaSan", maSan));
                    LamMoiForm();
                    BaoThanhCong("Đã xóa sân.");
                }
                TaiDanhSach();
            }
        }

        private void LamMoiForm()
        {
            hfMaSan.Value = hfHinhAnhCu.Value = "";
            txtTenSan.Text = txtMoTa.Text = "";
            ddlLoaiSan.SelectedIndex = 0;
            ddlTrangThai.SelectedIndex = 0;
            imgHienTai.Visible = false;
            litTieuDeForm.Text = "Thêm sân mới";
            btnLuu.Text = "Thêm sân";
        }

        private void BaoThanhCong(string s) { lblThongBao.CssClass = "thong-bao"; lblThongBao.Text = s; }
        private void BaoLoi(string s) { lblThongBao.CssClass = "loi"; lblThongBao.Text = s; }
    }
}