using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;
using QLSanBong.DAL;

namespace QLSanBong.Admin
{
    public partial class ThongKe : Page
    {
        // Tên cột hiển thị có dấu
        private static readonly Dictionary<string, string> TenCot = new Dictionary<string, string>
        {
            { "TenSan", "Tên sân" }, { "TenLoai", "Loại sân" }, { "SoTran", "Số trận" },
            { "DoanhThu", "Doanh thu (đ)" }, { "Nam", "Năm" }, { "Thang", "Tháng" },
            { "Ngay", "Ngày" }, { "SoDon", "Số đơn" }
        };

        protected void Page_Init(object sender, EventArgs e)
        {
            gvTheoSan.RowDataBound += DinhDangDong;
            gvDoanhThu.RowDataBound += DinhDangDong;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            ddlLoaiSan.DataSource = DataProvider.LayBang("SELECT MaLoai, TenLoai FROM LoaiSan ORDER BY MaLoai");
            ddlLoaiSan.DataTextField = "TenLoai";
            ddlLoaiSan.DataValueField = "MaLoai";
            ddlLoaiSan.DataBind();
            ddlLoaiSan.Items.Insert(0, new ListItem("-- Tất cả --", ""));

            // Mặc định: từ đầu năm đến hôm nay
            txtTuNgay.Text = new DateTime(DateTime.Today.Year, 1, 1).ToString("yyyy-MM-dd");
            txtDenNgay.Text = DateTime.Today.ToString("yyyy-MM-dd");

            TaiThongKe();
        }

        // Tạo bộ tham số MỚI cho mỗi lần gọi (một SqlParameter không dùng lại được cho lệnh khác)
        private SqlParameter[] ThamSo()
        {
            DateTime tu = DateTime.Parse(txtTuNgay.Text);
            DateTime den = DateTime.Parse(txtDenNgay.Text);
            return new[]
            {
                new SqlParameter("@TuNgay", SqlDbType.Date) { Value = tu },
                new SqlParameter("@DenNgay", SqlDbType.Date) { Value = den },
                new SqlParameter("@MaLoai", SqlDbType.Int)
                    { Value = ddlLoaiSan.SelectedValue == "" ? (object)DBNull.Value : int.Parse(ddlLoaiSan.SelectedValue) }
            };
        }

        private bool NgayHopLe()
        {
            DateTime d;
            return DateTime.TryParse(txtTuNgay.Text, out d) && DateTime.TryParse(txtDenNgay.Text, out d);
        }

        private void TaiThongKe()
        {
            if (!NgayHopLe()) return;

            // 1. Số liệu tổng
            DataTable tong = DataProvider.LayBang(
                "SELECT ISNULL(SUM(tt.SoTien), 0) AS TongTien, COUNT(tt.MaThanhToan) AS SoDon " +
                "FROM ThanhToan tt JOIN DatSan ds ON ds.MaDatSan = tt.MaDatSan JOIN San s ON s.MaSan = ds.MaSan " +
                "WHERE ds.NgayDa BETWEEN @TuNgay AND @DenNgay AND (@MaLoai IS NULL OR s.MaLoai = @MaLoai)",
                ThamSo());
            litTongDoanhThu.Text = Convert.ToDecimal(tong.Rows[0]["TongTien"]).ToString("N0") + " đ";
            litSoDonHoanThanh.Text = tong.Rows[0]["SoDon"].ToString();
            litSoDonHuy.Text = DataProvider.LayGiaTri(
                "SELECT COUNT(*) FROM DatSan ds JOIN San s ON s.MaSan = ds.MaSan " +
                "WHERE ds.TrangThai = N'Đã hủy' AND ds.NgayDa BETWEEN @TuNgay AND @DenNgay " +
                "AND (@MaLoai IS NULL OR s.MaLoai = @MaLoai)", ThamSo()).ToString();

            // 2. Biểu đồ cột ngang doanh thu theo sân
            DataTable bd = DataProvider.LayBang(
                "SELECT s.TenSan, ISNULL(SUM(tt.SoTien), 0) AS DoanhThu " +
                "FROM San s " +
                "LEFT JOIN DatSan ds ON ds.MaSan = s.MaSan AND ds.NgayDa BETWEEN @TuNgay AND @DenNgay " +
                "LEFT JOIN ThanhToan tt ON tt.MaDatSan = ds.MaDatSan " +
                "WHERE (@MaLoai IS NULL OR s.MaLoai = @MaLoai) " +
                "GROUP BY s.TenSan ORDER BY s.TenSan", ThamSo());
            decimal max = 1;
            foreach (DataRow r in bd.Rows) max = Math.Max(max, Convert.ToDecimal(r["DoanhThu"]));
            StringBuilder sb = new StringBuilder("<div class='bieu-do'>");
            foreach (DataRow r in bd.Rows)
            {
                decimal dt = Convert.ToDecimal(r["DoanhThu"]);
                int phanTram = (int)(dt * 70 / max);   // thanh dài nhất chiếm 70% chiều rộng
                sb.Append("<div class='bd-dong'><span class='bd-ten'>" + Server.HtmlEncode(r["TenSan"].ToString()) +
                          "</span><div class='bd-thanh' style='width:" + phanTram + "%'></div>" +
                          "<span class='bd-so'>" + dt.ToString("N0") + " đ</span></div>");
            }
            sb.Append("</div>");
            litBieuDo.Text = sb.ToString();

            // 3. Hai thủ tục thống kê có sẵn trong CSDL
            gvTheoSan.DataSource = DataProvider.LayBang("sp_ThongKeTheoSan", ThamSo());
            gvTheoSan.DataBind();
            gvDoanhThu.DataSource = DataProvider.LayBang("sp_ThongKeDoanhThu", ThamSo());
            gvDoanhThu.DataBind();
        }

        protected void btnXem_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;
            gvDoanhThu.PageIndex = 0;
            TaiThongKe();
        }

        protected void gvDoanhThu_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvDoanhThu.PageIndex = e.NewPageIndex;
            TaiThongKe();
        }

        // Đổi tên cột sang tiếng Việt có dấu; định dạng số tiền và ngày
        private void DinhDangDong(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.Header)
            {
                foreach (TableCell o in e.Row.Cells)
                    if (TenCot.ContainsKey(o.Text)) o.Text = TenCot[o.Text];
                return;
            }
            if (e.Row.RowType != DataControlRowType.DataRow) return;

            DataRowView drv = (DataRowView)e.Row.DataItem;
            for (int i = 0; i < drv.Row.ItemArray.Length && i < e.Row.Cells.Count; i++)
            {
                object v = drv.Row.ItemArray[i];
                if (v is decimal) e.Row.Cells[i].Text = ((decimal)v).ToString("N0");
                else if (v is DateTime) e.Row.Cells[i].Text = ((DateTime)v).ToString("dd/MM/yyyy");
            }
        }

        // Xuất kết quả thống kê ra tệp XML để tải về
        protected void btnXuatXml_Click(object sender, EventArgs e)
        {
            if (!IsValid || !NgayHopLe()) return;

            DataSet ds = new DataSet("ThongKe");
            DataTable theoSan = DataProvider.LayBang("sp_ThongKeTheoSan", ThamSo()).Copy();
            theoSan.TableName = "TheoSan";
            DataTable theoThang = DataProvider.LayBang("sp_ThongKeDoanhThu", ThamSo()).Copy();
            theoThang.TableName = "DoanhThuTheoThang";
            ds.Tables.Add(theoSan);
            ds.Tables.Add(theoThang);

            string tenTep = "ThongKe_" + DateTime.Parse(txtTuNgay.Text).ToString("yyyyMMdd") +
                            "_" + DateTime.Parse(txtDenNgay.Text).ToString("yyyyMMdd") + ".xml";
            Response.Clear();
            Response.ContentType = "application/xml";
            Response.ContentEncoding = Encoding.UTF8;
            Response.AddHeader("Content-Disposition", "attachment; filename=" + tenTep);
            ds.WriteXml(Response.OutputStream, XmlWriteMode.IgnoreSchema);
            Response.End();
        }
    }
}