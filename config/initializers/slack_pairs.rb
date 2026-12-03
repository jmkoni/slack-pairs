SlackPairs.configure do |config|
  config.token = ENV["SLACK_OAUTH_TOKEN"]
  config.pairing_channel = ENV["PAIRING_CHANNEL"]
  config.groups_channel = ENV["GROUPS_CHANNEL"]
  config.mod_channel = ENV["MOD_CHANNEL"]
  config.contact_name = "Jennifer"
  config.logger = Rails.logger

  config.ignored_user_ids = [
    "U02F2U3RQKS", # channitor
    "U01URMWE2UB" # modbot
  ]

  # Private channels users can join with /add-to-channel. Listed in this order by "/add-to-channel help".
  config.channels = {
    aapi: {channel_id: "C01TNFWDA9W", description: "for Asian and Pacific Islander APers"},
    accountabilibuddies: {channel_id: "C021TR2N5FZ", description: "for fitness/weight loss accountability"},
    ap_money_diaries: {channel_id: "C03JM3H264S", description: "for discussing personal finance and money management"},
    bipoc: {channel_id: "C01SYB3QMNW", description: "for anyone who identifies as BIPOC"},
    bipolar_bpd_support: {channel_id: "C04RFB6NCG5", description: "safe space for talking about the highs and lows of mood management"},
    cheersqueers: {channel_id: "C01T4KG9UUU", description: "LGBTQA+"},
    dungeons_and_dragons: {channel_id: "C0257UWRF8A", description: "if you want to play D&D"},
    latinidad: {channel_id: "C01SJ0F510F", description: "for Latinx APers"},
    nonmonogamy: {channel_id: "C03DRR18DEU", description: "safe space for discussing the ins and outs of nonmonogamy"},
    plus_size_party: {channel_id: "C01U01RDN06", description: "for plus-size APers"},
    south_asian: {channel_id: "C01SXKU357Y", description: "for South Asian APers"},
    submissions_september: {channel_id: "C05RZM5C8UE", description: "for submissions September accountability group"},
    wakanda: {channel_id: "C01SYCRDFCJ", description: "for Black APers"}
  }
end
