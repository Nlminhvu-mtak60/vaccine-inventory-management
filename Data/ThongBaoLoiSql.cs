using Microsoft.Data.SqlClient;

namespace VaxStock.Data;

/// <summary>Chuyển lỗi SQL Server (THROW trong thủ tục, trigger, ràng buộc) thành thông báo dễ đọc.</summary>
public static class ThongBaoLoiSql
{
    public static string Tao(SqlException ex)
    {
        if (ex.Errors.Count == 0) return ex.Message;
        var e = ex.Errors[0];
        return e.Number switch
        {
            547 => "Dữ liệu vi phạm ràng buộc: " + e.Message,
            2627 or 2601 => "Mã hoặc giá trị đã tồn tại: " + e.Message,
            _ => e.Message
        };
    }
}
