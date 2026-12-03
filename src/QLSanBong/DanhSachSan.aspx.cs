using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using QLSanBong.DAL;

namespace QLSanBong
{
    public partial class DanhSachSan : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Nạp danh sách loại sân vào DropDownList
                ddlLoaiSan.DataSource = DataProvider.LayBang("SELECT MaLoai, TenLoai FROM LoaiSan ORDER BY MaLoai");
                ddlLoaiSan.DataTextField = "TenLoai";
                ddlLoaiSan.DataValueField = "MaLoai";
                ddlLoaiSan.DataBind();
                ddlLoaiSan.Items.Insert(0, new ListItem("-- Tất cả --", ""));

                // Nhận từ khóa từ QueryString (ví dụ: DanhSachSan.aspx?tukhoa=LED)
                txtTuKhoa.Text = Request.QueryString["tukhoa"] ?? "";
                TaiDanhSach();
            }
        }

        private void TaiDanhSach()
        {
            string sql =
                "SELECT s.MaSan, s.TenSan, s.MoTa, s.HinhAnh, l.TenLoai, " +
                "       (SELECT MIN(b.DonGia) FROM BangGia b WHERE b.MaLoai = s.MaLoai) AS GiaTu " +
                "FROM San s JOIN LoaiSan l ON s.MaLoai = l.MaLoai " +
                "WHERE s.TrangThai = N'Hoạt động' ";
            List<SqlParameter> thamSo = new List<SqlParameter>();

            // Tìm kiếm tương đối theo tên sân hoặc mô tả (LIKE)
            string tuKhoa = txtTuKhoa.Text.Trim();
            if (tuKhoa != "")
            {
                sql += "AND (s.TenSan LIKE @TuKhoa OR s.MoTa LIKE @TuKhoa OR l.TenLoai LIKE @TuKhoa) ";
                thamSo.Add(new SqlParameter("@TuKhoa", "%" + tuKhoa + "%"));
            }

            // Lọc theo loại sân
            if (ddlLoaiSan.SelectedValue != "")
            {
                sql += "AND s.MaLoai = @MaLoai ";
                thamSo.Add(new SqlParameter("@MaLoai", int.Parse(ddlLoaiSan.SelectedValue)));
            }

            sql += "ORDER BY s.TenSan";

            DataTable dt = DataProvider.LayBang(sql, thamSo.ToArray());
            dlSan.DataSource = dt;
            dlSan.DataBind();

            lblKetQua.Text = dt.Rows.Count > 0
                ? "Tìm thấy " + dt.Rows.Count + " sân."
                : "Không tìm thấy sân nào phù hợp.";
        }

        protected void btnTim_Click(object sender, EventArgs e)
        {
            TaiDanhSach();
        }

        protected void btnXoaLoc_Click(object sender, EventArgs e)
        {
            txtTuKhoa.Text = "";
            ddlLoaiSan.SelectedIndex = 0;
            TaiDanhSach();
        }
    }
}