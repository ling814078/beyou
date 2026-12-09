# BeYou 活動與公告管理後台｜Supabase 設定

## 已新增檔案
- `admin.html`：琳琳專用登入後台，可新增、編輯、發布、封存及刪除活動與公告。
- `supabase-config.js`：前端公開連線設定（只放 Project URL 與 anon/publishable key）。
- `supabase-schema.sql`：資料表、Row Level Security（RLS）與管理者權限規則。
- 官網 `index.html`：會讀取已發布活動與公告；Supabase 尚未設定時保留原本靜態活動內容。

## 一次性設定步驟
1. 到 Supabase 建立一個新 Project。
2. 在 Authentication > Providers 確認 Email 登入已啟用。
3. 在 Authentication > Users 建立琳琳自己的 Email/Password 管理者帳號。
4. 複製該使用者 UUID。
5. 打開 SQL Editor，貼上 `supabase-schema.sql`。先把最後的 `YOUR_AUTH_USER_UUID` 換成剛才的 UUID，再執行。
6. 在 Project Settings > API 複製 Project URL 與 anon/publishable key。
7. 編輯 `supabase-config.js`，填入 URL 與 anon/publishable key。不可填 service_role key。
8. Commit 後等待 GitHub Pages 部署完成。
9. 開啟 `https://ling814078.github.io/beyou/admin.html`，用管理者帳號登入。

## 權限與安全
- 公開訪客只能讀取 status = published 的活動與公告。
- 只有 `site_admins` 中登記的使用者可新增、修改、刪除資料。
- 後台登入後還會檢查使用者 UUID 是否在管理者名單內。
- 不建立公開註冊介面；只在 Supabase 後台建立唯一管理者帳號。
- 不要把 service_role key、管理者密碼或其他秘密放進 GitHub repository。
- GitHub Pages 是靜態託管；管理權限由 Supabase Auth + RLS 保護。

## 資料欄位
### events
標題、分類、介紹、開始／結束時間、地點、地址、費用、報名截止、人數上限、報名網址、主辦夥伴、狀態、置頂。

### announcements
標題、內容、分類、關聯活動、狀態、置頂、發布時間。

## 日常操作
1. 開啟 admin.html 登入。
2. 在「活動管理」或「公告管理」新增內容。
3. 狀態選「發布中」後儲存，公開官網才會顯示。
4. 內容修改後儲存，官網重新整理即可看到更新。
5. 活動結束可改為「封存」；公告可封存保留紀錄。

## 注意
這一版先完成活動與公告 CMS。報名仍使用既有 Google 表單；LINE 推播仍由管理者手動分享官網連結，尚未串接 LINE Messaging API。
