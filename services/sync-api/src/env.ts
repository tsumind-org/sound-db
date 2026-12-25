export interface Env {
  /** Chỉ còn dữ liệu tài khoản của bản cũ (ADR-0013): không route nào đọc hay ghi, `cleanup` xoá dần phần hết hạn. */
  DB: D1Database;
  ASSETS?: Fetcher;
}

export type AppEnv = { Bindings: Env };
