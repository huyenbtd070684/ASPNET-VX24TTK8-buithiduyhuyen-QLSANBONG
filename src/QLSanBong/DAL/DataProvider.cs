using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace QLSanBong.DAL
{
    /// <summary>
    /// Lớp truy cập dữ liệu dùng chung (ADO.NET).
    /// Câu lệnh bắt đầu bằng "sp_" được hiểu là thủ tục lưu trữ.
    /// </summary>
    public static class DataProvider
    {
        private static readonly string chuoiKetNoi =
            ConfigurationManager.ConnectionStrings["QLSanBong"].ConnectionString;

        private static SqlCommand TaoLenh(SqlConnection ketNoi, string sql, SqlParameter[] thamSo)
        {
            SqlCommand lenh = new SqlCommand(sql, ketNoi);
            if (sql.Trim().StartsWith("sp_", StringComparison.OrdinalIgnoreCase))
                lenh.CommandType = CommandType.StoredProcedure;
            if (thamSo != null)
                lenh.Parameters.AddRange(thamSo);
            return lenh;
        }

        /// <summary>SELECT trả về bảng dữ liệu (dùng SqlDataAdapter, DataSet).</summary>
        public static DataTable LayBang(string sql, params SqlParameter[] thamSo)
        {
            using (SqlConnection ketNoi = new SqlConnection(chuoiKetNoi))
            using (SqlCommand lenh = TaoLenh(ketNoi, sql, thamSo))
            using (SqlDataAdapter boDoc = new SqlDataAdapter(lenh))
            {
                DataSet ds = new DataSet();
                boDoc.Fill(ds);
                return ds.Tables.Count > 0 ? ds.Tables[0] : new DataTable();
            }
        }

        /// <summary>INSERT / UPDATE / DELETE, trả về số dòng bị ảnh hưởng.</summary>
        public static int ThucThi(string sql, params SqlParameter[] thamSo)
        {
            using (SqlConnection ketNoi = new SqlConnection(chuoiKetNoi))
            using (SqlCommand lenh = TaoLenh(ketNoi, sql, thamSo))
            {
                ketNoi.Open();
                return lenh.ExecuteNonQuery();
            }
        }

        /// <summary>Lấy một giá trị đơn (COUNT, SUM, mã vừa thêm...).</summary>
        public static object LayGiaTri(string sql, params SqlParameter[] thamSo)
        {
            using (SqlConnection ketNoi = new SqlConnection(chuoiKetNoi))
            using (SqlCommand lenh = TaoLenh(ketNoi, sql, thamSo))
            {
                ketNoi.Open();
                return lenh.ExecuteScalar();
            }
        }
    }
}