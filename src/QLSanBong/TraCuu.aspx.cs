using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;
using QLSanBong.DAL;

namespace QLSanBong
{
    public partial class TraCuu : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            ddlLoaiSan.DataSource = DataProvider.LayBang("SELECT MaLoai, TenLoai FROM LoaiSan ORDER BY MaLoai");
            ddlLoaiSan.DataTextField = "TenLoai";
            ddlLoaiSan.DataValueField = "MaLoai";
            ddlLoaiSan.DataBind();
            ddlLoaiSan.Items.Insert(0, new ListItem("-- Tất cả --", ""));

            // Ngày mặc định: hôm nay, hoặc lấy từ QueryString ?ngay=2026-12-05
            DateTime ngay;
            if (!DateTime.TryParse(Request.QueryString["ngay"], out ngay))
                ngay = DateTime.Today;
            txtNgay.Text = ngay.ToString("yyyy-MM-dd");

            HienLich();
        }

        protected void btnXem_Click(object sender, EventArgs e)
        {
            if (IsValid) HienLich();
        }

        private void HienLich()
        {
            DateTime ngay;
            if (!DateTime.TryParse(txtNgay.Text, out ngay))
            {
                lblTieuDe.Text = "Ngày không hợp lệ.";
                litLich.Text = "";
                return;
            }

            // 1. Danh sách sân (lọc theo loại nếu có chọn)
            string sqlSan = "SELECT MaSan, TenSan FROM San WHERE TrangThai = N'Hoạt động' ";
            List<SqlParameter> ts = new List<SqlParameter>();
            if (ddlLoaiSan.SelectedValue != "")
            {
                sqlSan += "AND MaLoai = @MaLoai ";
                ts.Add(new SqlParameter("@MaLoai", int.Parse(ddlLoaiSan.SelectedValue)));
            }
            sqlSan += "ORDER BY TenSan";
            DataTable dtSan = DataProvider.LayBang(sqlSan, ts.ToArray());

            // 2. Danh sách khung giờ
            DataTable dtGio = DataProvider.LayBang(
                "SELECT MaKhungGio, GioBatDau, GioKetThuc FROM KhungGio ORDER BY GioBatDau");

            // 3. Các ô đã có người đặt trong ngày (trừ đơn đã hủy)
            DataTable dtDat = DataProvider.LayBang(
                "SELECT MaSan, MaKhungGio FROM DatSan WHERE NgayDa = @NgayDa AND TrangThai <> N'Đã hủy'",
                new SqlParameter("@NgayDa", SqlDbType.Date) { Value = ngay });
            HashSet<string> daDat = new HashSet<string>();
            foreach (DataRow r in dtDat.Rows)
                daDat.Add(r["MaSan"] + "_" + r["MaKhungGio"]);

            // 4. Vẽ bảng lịch: hàng = khung giờ, cột = sân
            StringBuilder sb = new StringBuilder();
            sb.Append("<table class='lich'><tr><th>Khung giờ</th>");
            foreach (DataRow s in dtSan.Rows)
                sb.Append("<th>" + Server.HtmlEncode(s["TenSan"].ToString()) + "</th>");
            sb.Append("</tr>");

            int soTrong = 0;
            foreach (DataRow g in dtGio.Rows)
            {
                TimeSpan batDau = (TimeSpan)g["GioBatDau"];
                TimeSpan ketThuc = (TimeSpan)g["GioKetThuc"];
                bool quaGio = ngay.Date.Add(batDau) <= DateTime.Now;

                sb.Append("<tr><td class='gio'>" + batDau.ToString(@"hh\:mm") + " - " + ketThuc.ToString(@"hh\:mm") + "</td>");
                foreach (DataRow s in dtSan.Rows)
                {
                    string khoa = s["MaSan"] + "_" + g["MaKhungGio"];
                    if (daDat.Contains(khoa))
                        sb.Append("<td class='o-da-dat'>Đã đặt</td>");
                    else if (quaGio)
                        sb.Append("<td class='o-qua-gio'>–</td>");
                    else
                    {
                        string url = ResolveUrl("~/DatSan.aspx") + "?MaSan=" + s["MaSan"] +
                                     "&MaKhungGio=" + g["MaKhungGio"] + "&Ngay=" + ngay.ToString("yyyy-MM-dd");
                        sb.Append("<td class='o-trong'><a href='" + url + "'>Đặt</a></td>");
                        soTrong++;
                    }
                }
                sb.Append("</tr>");
            }
            sb.Append("</table>");

            litLich.Text = sb.ToString();
            lblTieuDe.Text = "Lịch ngày " + ngay.ToString("dd/MM/yyyy") + ": còn " + soTrong + " ô trống.";
        }
    }
}