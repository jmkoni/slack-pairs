# slack-pairs

This application is intended to be a self-hosted version of Donut, in addition to a bot that helps moderators of slack receive messages from their users. It can handle both groups and pairs.

The pairing and bot logic lives in the [`slack_pairs` gem](gem/README.md) in `gem/`. This Rails app receives Slack's slash-command webhooks, stores the workspace's settings in its database, and has a small admin site for changing them.

## System Requirements

**NOTE: if you want to use a version manager, please skip to the next section. Using a version manager is highly recommended.**

This application uses [Ruby 3.4.10](https://www.ruby-lang.org/en/documentation/installation/). You'll need the following
- [RubyGems](https://rubygems.org/pages/download) (installed with rvm)
- bundler (`gem install bundler`)
- required libraries (run `bundle install` from the application home directory)

### If you want to use a version manager

You can use either [rbenv](https://github.com/rbenv/rbenv) or [rvm](https://rvm.io). Further instructions assume use of rvm.
1. Install rvm.
2. `rvm install ruby-3.4.10`
3. `cd` into `slack-pairing` directory
4. This should create a `slack-pairs` gemset (a self-contained set of installed gems to avoid conflicts).
5. `gem install bundler`
6. `bundle install`
7. You are good to go!

## Running(ish) Locally

You need PostgreSQL running locally. Then:

1. `bin/rails db:setup` creates the database and imports the current settings and channels from `db/seeds.rb`.
2. `bin/rails 'users:create[you@example.com]'` adds you as an admin. Use the email on your Slack account.
3. Set two environment variables (only these two; everything else is in the database):
   - `SLACK_OAUTH_TOKEN`
   - `SLACK_SIGNING_SECRET` (only needed for the slash commands)
4. `bin/rails server`, then sign in at http://localhost:3000/session/new. The bot DMs you a sign-in link.

For the Slack tokens, you will likely need to talk to SRE to get access to the app within Slack. Keep in mind that, if you run the job on the first Monday of the month, it will generate the groups and send out messages. So run with care! To run:

`rake create_groups`

## Settings

Signed-in admins manage everything at `/admin`:

- **Settings**: the pairing, groups and mod channel IDs, pair and group sizes, the introduction messages, the contact name shown in error messages, and user IDs (usually bots) never to pair up or list as mods.
- **Channels**: the private channels users can join with `/add-to-channel`.
- **Admins**: who can sign in. There are no passwords: admins sign in with a one-time link the bot sends them by Slack DM, which expires after 15 minutes.

If you want to run individual methods, the best bet is to run `rails c` to open up the console. Then you can run any of the individual methods (at least if they aren't private). Example:

``` shell
> rails c
Loading development environment (Rails 8.1.4.1)
3.4.10 :001 > SlackPairs::Grouper.balance_pairs([[1,2],[3,4],[5]])
 => [[1, 2], [3, 4, 5]]
```
Note: You can do an example like this without setting the environment variables.

## Running tests

`bundle exec rspec` for the app (needs the local database), and `cd gem && bundle exec rspec` for the gem.
That's it!

## Running the linter

`bundle exec standardrb --fix`

## Deploying to Slack

1. Follow instructions and [create a new slack app](https://api.slack.com/authentication/basics)
2. Add the following Bot Token scopes to your slack app: `users:read`, `users:read.email` (for sign-in links), `mpim:write`, `im:write`, `chat:write`, `channels:join`, `channels:manage`, `groups:write`, `groups:read`, `mpim:read`, `im:read`, and `channels:read`. *OR* copy `.slack_manifest.yml`, update the app name, and save an hour of your time. If you add a scope to an existing app, reinstall it to your workspace for the scope to take effect.
3. Create a new app in Heroku and add the Heroku Postgres and Heroku Scheduler add-ons. Migrations run automatically on each deploy (see `Procfile`).
4. Get your oauth token for your newly created slack app. To do this, go to "OAuth & Permissions", then, after installing the app, get the token from "OAuth Tokens for Your Workspace". Store as `SLACK_OAUTH_TOKEN` in Heroku's config vars.
5. Add `SLACK_SIGNING_SECRET` to Heroku's config vars. Get this from "Basic Information" -> "Signing Secret".
6. Deploy the app, then import the settings and channels once with `heroku run bin/rails db:seed`, and add yourself as an admin with `heroku run bin/rails 'users:create[you@example.com]'`.
7. Sign in at `https://your-app.herokuapp.com/session/new` and set the pairing and groups channel IDs on the Settings page. Get a channel's ID by opening the channel in Slack in a browser; it's the part of the URL starting with "C".
8. In Heroku Scheduler, add a **daily** job running `bundle exec rake create_groups` (e.g. at 13:00 UTC, 9 AM Eastern). It only does anything on the first Monday of the month.

If you used to set `PAIRING_CHANNEL`, `GROUPS_CHANNEL` and `MOD_CHANNEL` as environment variables, they're copied into the database the first time the app runs, and can be removed afterwards.

If you are using the modbot portion:

1. Set the mod channel ID on the Settings page.
2. Go to your app in Slack (where you added the bot tokens), go to slash commands and create a new one. Command should be:

- Command: `/mods`
- Request URL: `https://your-app.herokuapp.com/mod`
- Short Description: `Notifies the mods channel`
- Usage Hint: `<message to mods>`

3. For the `/add-to-channel` functionality, add a second slash command:

- Command: `/add-to-channel`
- Request URL: `https://your-app.herokuapp.com/channels`
- Short Description: `Adds you to the requested private channel`
- Usage Hint: `<channel identifier> or help`

4. Add the channels people can join on the Channels page. The bot must be a member of each channel to invite people to it.


## Updating the gems

Dependabot is turned on, but if you want to do it manually, run:

`bundle update`

## Updating the schedule

The job runs daily from Heroku Scheduler (see step 8 above) and only does anything on the first Monday of the month. Change the time in the Heroku Scheduler dashboard.
