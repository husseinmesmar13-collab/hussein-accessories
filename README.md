# Hussein Accessories — starter store

A clean-start responsive Arabic-first storefront built with React + Vite and Supabase. The UI includes product browsing/search/category filters, cart, WhatsApp order handoff, and an admin sign-in/add-product starter panel.

## Free-first setup

1. Install Node.js (LTS) on a computer.
2. Create a free Supabase project at https://supabase.com/dashboard.
3. In Supabase → SQL Editor, run `supabase-schema.sql`.
4. In Supabase → Authentication → Users, create your admin user. Copy that user's UUID and run the final `insert into public.admin_users...` statement in the SQL file with the real UUID.
5. Copy `.env.example` to `.env` and fill in the Project URL and anon/public key from Supabase → Project Settings → API.
6. In this folder run:

   ```bash
   npm install
   npm run dev
   ```

7. Open the local URL Vite prints. For a free public deployment, use a static host such as Cloudflare Pages or Netlify and add the same environment variables in its project settings.

## Important security notes

- Retail products are in `products`.
- Wholesale prices are in a separate `product_wholesale` table with admin-only row-level security. Never add wholesale fields to the public products query.
- `admin_users` is the allowlist for admin access. The first admin is added manually by the project owner using their Supabase Auth UUID.
- This starter is not yet a complete invoicing/variant manager: customer/order tables and the secure schema are included, while the UI currently provides product listing, cart and basic product creation. Add variant-level inventory and invoice screens in the next development pass.
- No payment provider is configured. Orders are handed off to WhatsApp.

## Brand/contact defaults

- Brand: Hussein Accessories
- Slogan: All you need in one place
- WhatsApp: +961 81 076 835
- Colors: charcoal, turquoise, subtle gold
