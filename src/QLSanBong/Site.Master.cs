using System;
using System.Web.UI;

namespace QLSanBong
{
    public partial class Site : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Nếu đã đăng nhập thì hiện "Xin chào, ..." và nút Đăng xuất
            if (Session["HoTen"] != null)
            {
                phKhach.Visible = false;
                phThanhVien.Visible = true;
                litHoTen.Text = Server.HtmlEncode(Session["HoTen"].ToString());
                // Chỉ Admin mới thấy liên kết Quản trị
                lnkQuanTri.Visible = Session["VaiTro"] != null
                                     && Session["VaiTro"].ToString() == "Admin";
            }
        }

        protected void lnkDangXuat_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Default.aspx");
        }
    }
}