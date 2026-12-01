// Trang Tài khoản (ADR-0009: dữ liệu đo chỉ ở thiết bị, máy chủ chỉ giữ tài khoản, thiết bị, nhật ký): gọi API cùng gốc bằng cookie phiên (HttpOnly). Mọi lệnh ghi gửi header chống CSRF.
// Chữ từ máy chủ chỉ gán qua textContent, không bao giờ qua innerHTML.
import { d, den, dien, lang, ngay as ngayX, ngayGio } from './i18n';

const j = d.js;
const $ = <T extends HTMLElement>(id: string) => document.getElementById(id) as T;

interface Pro { active: boolean; pro_until: number; badge: string }
interface Me { display_name: string; email: string | null; pro: Pro | null }
interface Device { id: string; name: string; platform: string; last_seen_at: number }

async function api<T>(path: string, init: RequestInit = {}): Promise<T> {
  const headers = new Headers(init.headers);
  headers.set('Accept', 'application/json');
  if (init.method && init.method !== 'GET') headers.set('X-Sdb-Csrf', '1');
  const res = await fetch(path, { ...init, headers, credentials: 'same-origin' });
  if (res.status === 204) return undefined as T;
  const body = await res.json().catch(() => ({ message: dien(j.loiHttp, { x: res.status }) }));
  // Thông báo lỗi của máy chủ là tiếng Việt ⇒ trang tiếng Anh dùng câu chung kèm mã lỗi.
  const msg = lang === 'vi' ? body.message : body.code ? `${j.thatBai} (${body.code})` : undefined;
  if (!res.ok) throw Object.assign(new Error(msg ?? j.loi), { status: res.status });
  return body as T;
}

const ngay = (s: number) => ngayX(new Date(s * 1000));

function o(text: string, cls?: string) {
  const td = document.createElement('td');
  td.textContent = text;
  if (cls) td.className = cls;
  return td;
}

function baoLoi(e: unknown) {
  const el = $('thong-bao');
  el.textContent = (e as Error)?.message || j.thatBai;
  el.hidden = false;
  if ((e as { status?: number }).status === 401) location.href = den('/dang-nhap/');
}

/** Bọc thao tác của người dùng: lỗi hiện thành thông báo, không thành lỗi ngầm. */
const an = (fn: () => Promise<unknown>) => () => {
  $('thong-bao').hidden = true;
  fn().catch(baoLoi);
};

async function taiThietBi() {
  const r = await api<{ devices: Device[] }>('/api/v1/me/devices');
  $('dong-thiet-bi').replaceChildren(
    ...r.devices.map((d) => {
      const tr = document.createElement('tr');
      tr.append(o(d.name), o(d.platform), o(ngayGio(new Date(d.last_seen_at))));
      const td = document.createElement('td');
      const b = document.createElement('button');
      b.className = 'nut nut--phu nut--nho';
      b.type = 'button';
      b.textContent = j.dangXuatThietBi;
      b.addEventListener('click', an(async () => {
        if (!confirm(dien(j.xacNhanDangXuat, { x: d.name }))) return;
        await api(`/api/v1/me/devices/${encodeURIComponent(d.id)}`, { method: 'DELETE' });
        await Promise.all([taiThietBi(), taiHoatDong()]);
      }));
      td.append(b);
      tr.append(td);
      return tr;
    }),
  );
}

const TEN_SU_KIEN = j.suKien;

async function taiHoatDong() {
  const r = await api<{ events: { event: string; at: number }[] }>('/api/v1/me/activity');
  $('dong-hoat-dong').replaceChildren(
    ...r.events.map((e) => {
      const tr = document.createElement('tr');
      tr.append(o(TEN_SU_KIEN[e.event] ?? e.event), o(ngayGio(new Date(e.at))));
      return tr;
    }),
  );
}

/** Trạng thái TsuMIND Pro (PRODUCT_POLICY 3.7, 7.2): mua/gia hạn ở tsudev.com, không nhúng thanh toán vào trang này. */
function hienPro(pro: Pro | null) {
  const el = $('trang-thai-pro');
  if (!pro) {
    el.textContent = j.proLoi;
    return;
  }
  if (pro.active) {
    el.textContent = dien(j.proToi, { x: ngay(pro.pro_until) });
    $('nut-pro').textContent = j.giaHan;
  } else {
    el.textContent = j.proMienPhi;
  }
}

async function khoiDong() {
  try {
    const trangThai = await api<{ signed_in: boolean }>('/api/v1/auth/status');
    if (!trangThai.signed_in) {
      $('trang-thai').hidden = true;
      $('chua-dang-nhap').hidden = false;
      return;
    }
    const me = await api<Me>('/api/v1/me');
    $('trang-thai').hidden = true;
    $('da-dang-nhap').hidden = false;
    $('ten').textContent = me.display_name;
    $('email').textContent = me.email ?? '';
    hienPro(me.pro);
    await Promise.all([taiThietBi(), taiHoatDong()]);
  } catch (e) {
    if ((e as { status?: number }).status === 401) {
      $('trang-thai').hidden = true;
      $('chua-dang-nhap').hidden = false;
    } else {
      $('trang-thai').textContent = dien(j.khongTai, { x: (e as Error).message });
    }
  }
}

$('nut-xuat').addEventListener('click', () => { location.href = '/api/v1/me/export'; });
$('nut-dang-xuat').addEventListener('click', an(async () => {
  await api('/api/v1/auth/web-logout', { method: 'POST' });
  location.href = den('/');
}));
$('nut-xoa').addEventListener('click', an(async () => {
  const go = prompt(j.nhapXacNhan);
  if (go === null) return;
  if (go.trim() !== 'xoa-vinh-vien') throw new Error(j.sai);
  await api('/api/v1/me', { method: 'DELETE', headers: { 'X-Sdb-Confirm': 'xoa-vinh-vien' } });
  location.href = den('/');
}));
void khoiDong();
