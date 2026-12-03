using System.Data;
using System.Data.Common;
using Dapper;
using Microsoft.Data.SqlClient;

namespace VaxStock.Data;

/// <summary>
/// Lớp cơ sở cho mọi repository: gom các thao tác Dapper dùng chung
/// (đọc danh sách, đọc một dòng, gọi thủ tục, chạy trong giao dịch, ghi nhật ký).
/// Các repository cụ thể kế thừa lớp này và chỉ viết câu SQL của mình.
/// </summary>
public abstract class RepositoryBase
{
    protected readonly IKetNoiCsdl KetNoi;

    protected RepositoryBase(IKetNoiCsdl ketNoi)
    {
        KetNoi = ketNoi;
    }

    protected async Task<List<T>> DocDanhSach<T>(string sql, object? thamSo = null,
        CommandType loai = CommandType.Text)
    {
        await using var con = KetNoi.TaoKetNoi();
        return (await con.QueryAsync<T>(sql, thamSo, commandType: loai)).ToList();
    }

    protected async Task<T?> DocMot<T>(string sql, object? thamSo = null)
    {
        await using var con = KetNoi.TaoKetNoi();
        return await con.QueryFirstOrDefaultAsync<T>(sql, thamSo);
    }

    protected async Task<T?> DocGiaTri<T>(string sql, object? thamSo = null)
    {
        await using var con = KetNoi.TaoKetNoi();
        return await con.ExecuteScalarAsync<T>(sql, thamSo);
    }

    protected async Task<int> ThucThi(string sql, object? thamSo = null)
    {
        await using var con = KetNoi.TaoKetNoi();
        return await con.ExecuteAsync(sql, thamSo);
    }

    protected async Task GoiThuTuc(string tenThuTuc, object thamSo)
    {
        await using var con = KetNoi.TaoKetNoi();
        await con.ExecuteAsync(tenThuTuc, thamSo, commandType: CommandType.StoredProcedure);
    }

    /// <summary>Chạy một công việc trong giao dịch; lỗi thì hoàn tác toàn bộ.</summary>
    protected async Task<T> TrongGiaoDich<T>(Func<SqlConnection, DbTransaction, Task<T>> congViec)
    {
        await using var con = KetNoi.TaoKetNoi();
        await con.OpenAsync();
        await using var tx = await con.BeginTransactionAsync();
        try
        {
            var ketQua = await congViec(con, tx);
            await tx.CommitAsync();
            return ketQua;
        }
        catch
        {
            // Trigger có ROLLBACK đã tự kết thúc giao dịch; khi đó lệnh hoàn tác lần hai sẽ lỗi và được bỏ qua.
            try { await tx.RollbackAsync(); } catch (Exception) { }
            throw;
        }
    }

    /// <summary>Sinh mã kế tiếp dạng tiền tố + số (ví dụ PN009, LO14, NK0048), khóa bảng để không trùng.</summary>
    protected static async Task<string> SinhMaMoi(SqlConnection con, DbTransaction tx,
        string bang, string cotMa, string tienTo, int soChuSo)
    {
        var so = await con.ExecuteScalarAsync<int>(
            $"SELECT ISNULL(MAX(TRY_CAST(SUBSTRING({cotMa}, {tienTo.Length + 1}, 10) AS INT)), 0) + 1 " +
            $"FROM {bang} WITH (UPDLOCK, HOLDLOCK) WHERE {cotMa} LIKE '{tienTo}%'",
            transaction: tx);
        return tienTo + so.ToString("D" + soChuSo);
    }

    /// <summary>Ghi một dòng vào NHATKYTHAOTAC trong cùng giao dịch.</summary>
    protected static Task GhiNhatKy(SqlConnection con, DbTransaction tx, string maNV, string hanhDong,
        string loaiDoiTuong, string maDoiTuong, string? truoc, string? sau, string? lyDo = null)
        => con.ExecuteAsync(@"
            INSERT INTO NHATKYTHAOTAC (MaNV, HanhDong, LoaiDoiTuong, MaDoiTuong, NoiDungTruoc, NoiDungSau, LyDo)
            VALUES (@maNV, @hanhDong, @loaiDoiTuong, @maDoiTuong, @truoc, @sau, @lyDo)",
            new { maNV, hanhDong, loaiDoiTuong, maDoiTuong, truoc, sau, lyDo }, tx);

    protected static string? Rong(string? s) => string.IsNullOrWhiteSpace(s) ? null : s;
}
