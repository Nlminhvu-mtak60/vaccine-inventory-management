using System.Text.RegularExpressions;
using VaxStock.Models;

namespace VaxStock.Services.TroLyAi;

/// <summary>Kiểm tra câu lệnh SQL do AI sinh ra trước khi chạy.</summary>
public interface IBoKiemTraSql
{
    /// <summary>Trả về câu lệnh đã chuẩn hóa nếu hợp lệ; ném LoiNghiepVu nếu không.</summary>
    string KiemTra(string sql);
}

/// <summary>
/// Lớp chặn thứ nhất (lớp thứ hai là quyền của app_ai trong CSDL):
/// chỉ cho một câu SELECT/WITH, không dấu chấm phẩy, không chú thích, không từ khóa ghi/sửa dữ liệu.
/// </summary>
public partial class BoKiemTraSql : IBoKiemTraSql
{
    [GeneratedRegex(@"\b(INSERT|UPDATE|DELETE|MERGE|DROP|ALTER|CREATE|TRUNCATE|EXEC|EXECUTE|GRANT|REVOKE|DENY|REVERT|INTO|OPENROWSET|OPENQUERY|OPENDATASOURCE|OPENXML|BULK|WAITFOR|SHUTDOWN|DBCC|BACKUP|RESTORE|USE|SETUSER|KILL|RECONFIGURE|DECLARE|SET)\b",
        RegexOptions.IgnoreCase)]
    private static partial Regex TuKhoaCam();

    [GeneratedRegex(@"^(SELECT|WITH)\b", RegexOptions.IgnoreCase)]
    private static partial Regex BatDauHopLe();

    [GeneratedRegex(@"N?'([^']|'')*'")]
    private static partial Regex ChuoiTrongNhay();

    [GeneratedRegex(@"\b(sp_|xp_|fn_)|\bsys\.|INFORMATION_SCHEMA", RegexOptions.IgnoreCase)]
    private static partial Regex DoiTuongHeThong();

    public string KiemTra(string sql)
    {
        sql = (sql ?? "").Trim().TrimEnd(';').Trim();
        if (sql.Length == 0 || sql.Length > 4000) throw new LoiNghiepVu("Câu lệnh do AI sinh ra không hợp lệ.");
        if (!BatDauHopLe().IsMatch(sql)) throw new LoiNghiepVu("Trợ lý AI chỉ được chạy câu lệnh SELECT.");
        if (sql.Contains(';') || sql.Contains("--") || sql.Contains("/*"))
            throw new LoiNghiepVu("Câu lệnh do AI sinh ra chứa ký tự không cho phép.");

        // Bỏ chuỗi trong nháy đơn trước khi dò từ khóa để không chặn nhầm tên vắc xin
        var khongChuoi = ChuoiTrongNhay().Replace(sql, "''");
        var m = TuKhoaCam().Match(khongChuoi);
        if (m.Success) throw new LoiNghiepVu($"Câu lệnh do AI sinh ra có từ khóa bị cấm: {m.Value}.");
        if (DoiTuongHeThong().IsMatch(khongChuoi))
            throw new LoiNghiepVu("Câu lệnh do AI sinh ra truy cập đối tượng không cho phép.");
        return sql;
    }
}
