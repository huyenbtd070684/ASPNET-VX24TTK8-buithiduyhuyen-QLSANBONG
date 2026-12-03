using System.Security.Cryptography;
using System.Text;

namespace QLSanBong.DAL
{
    /// <summary>
    /// Các hàm tiện ích dùng chung.
    /// </summary>
    public static class TienIch
    {
        /// <summary>
        /// Băm mật khẩu bằng SHA-256, trả về chuỗi hex chữ thường (64 ký tự).
        /// Ví dụ: "123456" -> "8d969eef6ecad3c29a3a629280e686cf..."
        /// </summary>
        public static string BamMatKhau(string matKhau)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] kq = sha.ComputeHash(Encoding.UTF8.GetBytes(matKhau));
                StringBuilder sb = new StringBuilder();
                foreach (byte b in kq)
                    sb.Append(b.ToString("x2"));
                return sb.ToString();
            }
        }
    }
}