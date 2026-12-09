# IT Asset Inventory

A web app for managing an organization's IT assets: an inventory of equipment and
software licenses, maintenance scheduling, a support-ticket module with SLA tracking
and a kanban board, and role-based access backed by Supabase Row Level Security.

## Features

- **Assets**: equipment inventory with categories, status, location, owner,
  hardware specs and Excel export.
- **Licenses**: software licenses with type, seat usage and expiry date.
- **Maintenance**: scheduled maintenance tasks with priority, status and assignee.
- **Tickets**: support tickets per supplier, with SLA deadlines, an SLA indicator,
  an interaction timeline, a kanban view and a tickets dashboard.
- **Users and roles**: sign-up with admin approval, three roles (`viewer`,
  `manager`, `admin`), and an admin screen for approving users and assigning roles.
- **Password reset by staff**: the `admin-change-password` edge function lets an
  admin or manager set a new password for another user, using the service role
  key on the server side only.
- **Audit log**: an `audit_logs` table readable by admins and managers. The
  `admin-change-password` edge function writes a row for each password change
  and each blocked attempt; the client does not write to it.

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
   npm ci
   npm run dev
   ```

`npm run lint` and `npm run build` both pass on a clean `npm ci`.

New sign-ups get the `viewer` role and a `pending` status. To bootstrap the first
admin, insert an `admin` row for your user in `public.user_roles` and set your
profile's `status` to `approved` from the SQL editor.

## Security notes

- Every table has RLS enabled. Access is checked with the `public.has_role()`
  helper against the `user_roles` table.
- Assets, licenses, maintenance tasks, tickets, categories and suppliers: users see
  and edit rows they created (or are assigned to); managers and admins see and edit
  everything; deleting other users' rows is admin-only.
- Profiles: each user reads and updates their own profile; admins read and update
  all of them. Roles in `user_roles` are managed by admins only.

Fixes made in this repository:

- `public.confirm_user_email()` runs as `SECURITY DEFINER` and used to accept any
  signed-in caller. It now refuses to run unless the caller has the `admin` role,
  and `EXECUTE` is revoked from `PUBLIC` and `anon`.
- Self-approval: users could change the `status` column of their own profile. A
  `BEFORE UPDATE` trigger on `public.profiles` now rejects status changes from
  regular sessions unless the caller is an admin. Server-side roles without a user
  session (service role, SQL editor) are still allowed.
- Password resets: a manager could reset an admin's password through the edge
  function. Now only an admin can reset an admin's password; managers can still
  reset passwords of non-admin users.

These SQL changes were syntax-checked with the PostgreSQL parser (libpg_query),
but they have not been run against a real database. The edge function was
type-checked with `deno check` and its handler was run locally with a stubbed
`fetch`, but it has not been deployed or called against a real Supabase project.

No keys or project identifiers are committed; configuration comes from `.env`.

## Known limitations

These issues are known and not fixed yet:

- License keys: the creator of a license can still read its key, not only managers
  and admins.
- Ticket interactions: inserts do not check that `user_id` matches `auth.uid()`.
- Audit log: the `audit_logs` table has RLS enabled, with a read policy for admins
  and managers and no insert, update or delete policy. Only the
  `admin-change-password` edge function writes to it, with the service role key,
  for password changes and blocked attempts. There is no client-side audit
  logging. None of this has been tested against a running database.
- `has_role`, `get_user_role` and `is_user_approved` can be executed by any role.
- Pending (not yet approved) users can still insert their own records, because
  approval is not enforced in RLS.
- Dependencies: `npm audit` reports 14 vulnerabilities (4 high, 10 moderate), 11
  of them in production dependencies (`exceljs` and its archive libraries,
  `react-router`/`react-router-dom`, `zod`). `npm audit fix` without `--force`
  changes nothing; the suggested fixes need major version changes (`eslint` 10,
  `react-router-dom` 7, `zod` 4) or moving `exceljs` from 4.4.0 to 1.7.0, and
  they were not forced. Note: the `react-router` advisory concerns SSR
  hydration, and this app is a client-side SPA; that has not been verified
  further.

## Status

- Personal project, written with AI assistance.
- Built to manage IT assets for an organization's IT team. It was never deployed to
  production.
- No automated tests (Vitest is listed as a dev dependency, but there are no test files).
- The user interface is in Brazilian Portuguese.

## License

MIT. See [LICENSE](LICENSE).
