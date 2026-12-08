import { withSupabase } from 'npm:@supabase/server@1'

/** Permanently remove the authenticated user's Auth account.
 *
 * The client is RLS-scoped; the admin client is used only for the final Auth
 * deletion. The user ID comes from the verified JWT claims, never the request.
 */
export default {
  fetch: withSupabase({ auth: 'user' }, async (request, ctx) => {
    if (request.method !== 'POST') {
      return Response.json({ error: 'Method not allowed' }, { status: 405 })
    }

    const userId = ctx.userClaims?.id
    if (!userId) {
      return Response.json({ error: 'Unauthorized' }, { status: 401 })
    }

    const { error } = await ctx.supabaseAdmin.auth.admin.deleteUser(userId)
    if (error) {
      // Log only the provider error code/name; do not log user data or tokens.
      console.error('Account deletion failed', error.code ?? error.name)
      return Response.json(
        { error: 'Could not delete account' },
        { status: 500 },
      )
    }

    return Response.json({ ok: true })
  }),
}
