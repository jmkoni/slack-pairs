# Imports the settings that were hard-coded before they moved to the database.
# Run once after the first deploy (`heroku run bin/rails db:seed`). Safe to run again: it only fills in
# the contact name and bot IDs if they're still at their defaults, and skips channels that already exist.

setting = Setting.current
setting.contact_name = "Jennifer" if setting.contact_name == "an admin"
setting.ignored_user_ids = ["U02F2U3RQKS", "U01URMWE2UB"] if setting.ignored_user_ids.empty? # channitor, modbot
setting.save!

{
  aapi: ["C01TNFWDA9W", "for Asian and Pacific Islander APers"],
  accountabilibuddies: ["C021TR2N5FZ", "for fitness/weight loss accountability"],
  ap_money_diaries: ["C03JM3H264S", "for discussing personal finance and money management"],
  bipoc: ["C01SYB3QMNW", "for anyone who identifies as BIPOC"],
  bipolar_bpd_support: ["C04RFB6NCG5", "safe space for talking about the highs and lows of mood management"],
  cheersqueers: ["C01T4KG9UUU", "LGBTQA+"],
  dungeons_and_dragons: ["C0257UWRF8A", "if you want to play D&D"],
  latinidad: ["C01SJ0F510F", "for Latinx APers"],
  nonmonogamy: ["C03DRR18DEU", "safe space for discussing the ins and outs of nonmonogamy"],
  plus_size_party: ["C01U01RDN06", "for plus-size APers"],
  south_asian: ["C01SXKU357Y", "for South Asian APers"],
  submissions_september: ["C05RZM5C8UE", "for submissions September accountability group"],
  wakanda: ["C01SYCRDFCJ", "for Black APers"]
}.each do |name, (slack_channel_id, description)|
  Channel.find_or_create_by!(name: name) do |channel|
    channel.slack_channel_id = slack_channel_id
    channel.description = description
  end
end

puts "Imported settings and #{Channel.count} channels."
