// 本地测试用的 Cloudflare D1 替身（Node 22+ 自带 node:sqlite）。只实现礼品卡 Worker 用到的部分：
// prepare(sql).bind(...).first() / all() / run()，以及 db.batch([...])。
import { DatabaseSync } from 'node:sqlite';

export function makeD1(file = ':memory:') {
  const db = new DatabaseSync(file);
  db.exec('PRAGMA journal_mode = WAL');
  const norm = (v) => (v === undefined ? null : typeof v === 'boolean' ? (v ? 1 : 0) : v);
  class Stmt {
    constructor(sql, args = []) {
      this.sql = sql;
      this.args = args;
    }
    bind(...args) {
      return new Stmt(this.sql, args.map(norm));
    }
    async first() {
      const r = db.prepare(this.sql).get(...this.args);
      return r === undefined ? null : { ...r };
    }
    async all() {
      return { results: db.prepare(this.sql).all(...this.args).map((r) => ({ ...r })), success: true };
    }
    async run() {
      const r = db.prepare(this.sql).run(...this.args);
      return { success: true, meta: { changes: Number(r.changes), last_row_id: Number(r.lastInsertRowid) } };
    }
    _runSync() {
      const r = db.prepare(this.sql).run(...this.args);
      return { success: true, meta: { changes: Number(r.changes) } };
    }
  }
  return {
    prepare: (sql) => new Stmt(sql),
    async batch(stmts) {
      db.exec('BEGIN');
      try {
        const out = stmts.map((s) => s._runSync());
        db.exec('COMMIT');
        return out;
      } catch (e) {
        db.exec('ROLLBACK');
        throw e;
      }
    },
    _raw: db,
  };
}
