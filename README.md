# IT Asset Inventory

A web app for managing an organization's IT assets: an inventory of equipment and
software licenses, maintenance scheduling, a support-ticket module with SLA tracking
and a kanban board, an audit log, and role-based access.

## Features

- **Assets**: equipment inventory with categories, status, location, owner,
  hardware specs and Excel export.
- **Licenses**: software licenses with type, seat usage and expiry date.
- **Maintenance**: scheduled maintenance tasks with priority, status and assignee.
- **Tickets**: support tickets per supplier, with SLA deadlines, an SLA indicator,
  an interaction timeline, a kanban view and a tickets dashboard.
- **Users and roles**: sign-up with admin approval, three roles (`viewer`,
  `manager`, `admin`), admin screen for approving users and assigning roles.
- **Audit log**: an `audit_logs` table readable by admins and managers.
- **Edge function**: `admin-change-password` lets an admin or manager set a new
  password for another user, using the service role key on the server side only.

## Stack

- React 18 + TypeScript, built with Vite 7
- Tailwind CSS 3 with Radix UI primitives (shadcn/ui-style components) and lucide-react icons
- React Router 6, React Hook Form + Zod, TanStack Query, Recharts, date-fns, ExcelJS
- Supabase: Postgres with Row Level Security, Auth, and one Edge Function (Deno)

## Running locally

1. Create your own Supabase project.
2. Apply the SQL files in `supabase/migrations/` in filename order (Supabase CLI
   `supabase db push`, or paste them into the SQL editor one by one).
3. Optionally deploy the edge function in `supabase/functions/admin-change-password/`.
4. Copy `.env.example` to `.env` and fill in `VITE_SUPABASE_URL` and
   `VITE_SUPABASE_ANON_KEY` from your project's API settings.
5. Install and start:

   ```bash
   npm install
   npm run dev
   ```

New sign-ups get the `viewer` role and a `pending` status. To bootstrap the first
admin, insert an `admin` row for your user in `public.user_roles` and set your
profile's `status` to `approved` from the SQL editor.

## Security notes

- Every table has RLS enabled. Access is checked with the `public.has_role()`
  helper against the `user_roles` table.
- Assets, licenses, maintenance tasks, tickets, categories and suppliers: users see
  and edit rows they created (or are assigned to); managers and admins see and edit
  everything; deletes of other users' rows are admin-only.
- Profiles: each user reads and updates their own profile; admins read and update all.
  Roles in `user_roles` are managed by admins only.
- Audit logs: readable by admins and managers. There is no insert policy for
  regular users; the edge function writes entries with the service role.
- `public.confirm_user_email()` is `SECURITY DEFINER`. It now refuses to run unless
  the caller has the `admin` role, and `EXECUTE` is revoked from `PUBLIC` and `anon`.
- No keys or project identifiers are committed; configuration comes from `.env`.

## Status

- Personal project, written with AI assistance.
- Built to manage IT assets for a transport association. It was never deployed to
  production.
- No automated tests (Vitest is listed as a dev dependency, but there are no test files).
- The user interface is in Brazilian Portuguese.
- Known issues: a fresh `npm install` resolves `eslint-plugin-react-hooks` 7.1.x,
  whose newer rules make `npm run lint` fail; and `vite.config.ts` uses the terser
  minifier, which is not listed in `package.json`, so `npm run build` needs
  `npm install -D terser` first.

## License

MIT. See [LICENSE](LICENSE).
