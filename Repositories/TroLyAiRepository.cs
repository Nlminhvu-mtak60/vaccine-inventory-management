using Dapper;
using Microsoft.Data.SqlClient;
using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

public class TroLyAiRepository : RepositoryBase, ITroLyAiRepository
{
    public TroLyAiRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    /// <summary>
    /// Chạy câu lệnh trên kết nối riêng (không dùng chung pool), chuyển sang người dùng app_ai với NO REVERT
    /// nên câu lệnh không thể quay lại quyền của ứng dụng; app_ai chỉ có quyền SELECT trên các view.
    /// </summary>
    public async Task<(List<string> cot, List<Dictionary<string, object?>> dong)> ChayChiDoc(string sql, int toiDa)
    {
        await using var con = KetNoi.TaoKetNoiChiDoc();
        await con.OpenAsync();
        await con.ExecuteAsync("EXECUTE AS USER = 'app_ai' WITH NO REVERT");
        await using var cmd = new SqlCommand(sql, con) { CommandTimeout = 15 };
        await using var rd = await cmd.ExecuteReaderAsync();
        var cot = Enumerable.Range(0, rd.FieldCount).Select(rd.GetName).ToList();
        var dong = new List<Dictionary<string, object?>>();
        while (dong.Count < toiDa && await rd.ReadAsync())
        {
            var hang = new Dictionary<string, object?>();
            for (var i = 0; i < rd.FieldCount; i++)
                hang[string.IsNullOrEmpty(cot[i]) ? $"Cot{i + 1}" : cot[i]] = rd.IsDBNull(i) ? null : rd.GetValue(i);
            dong.Add(hang);
        }
        return (cot, dong);
    }

    public Task GhiNhatKy(string tenDangNhap, string cauHoi, string? sql, int? soDong, string? loi) => ThucThi(@"
        INSERT INTO NHATKY_AI (TenDangNhap, CauHoi, CauSQL, SoDong, Loi) VALUES (@tenDangNhap, @cauHoi, @sql, @soDong, @loi)",
        new { tenDangNhap, cauHoi, sql, soDong, loi = loi is null ? null : loi[..Math.Min(loi.Length, 500)] });
}
