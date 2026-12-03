RSpec.describe SlackPairs::Grouper do
  describe ".group_members" do
    it "groups members into appropriately sized groups" do
      groups = described_class.group_members(members: (1..11).to_a, group_size: 2)

      expect(groups.size).to eq(6)
      expect(groups.last.size).to eq(1)
      expect(groups.flatten).to match_array((1..11).to_a)
    end

    it "halves the group size when there are too few members for two full groups" do
      groups = described_class.group_members(members: (1..6).to_a, group_size: 4)

      expect(groups.map(&:size)).to eq([3, 3])
    end

    it "returns no groups for no members" do
      expect(described_class.group_members(members: [], group_size: 2)).to eq([])
    end

    it "does not modify the members passed in" do
      members = (1..5).to_a
      described_class.group_members(members: members, group_size: 2)

      expect(members).to eq((1..5).to_a)
    end
  end

  describe ".balance_pairs" do
    it "folds a leftover member into the last pair" do
      expect(described_class.balance_pairs([[1, 2], [3, 4], [5, 6], [7]])).to eq([[1, 2], [3, 4], [5, 6, 7]])
    end

    it "leaves even pairs alone" do
      expect(described_class.balance_pairs([[1, 2], [3, 4]])).to eq([[1, 2], [3, 4]])
    end
  end

  describe ".balance_groups" do
    it "evens out group sizes" do
      groups = described_class.balance_groups([[1, 2, 3, 4], [5, 6, 7, 8], [9]])

      expect(groups.last).to contain_exactly(9, 8, 4)
      expect(groups.map(&:size)).to eq([3, 3, 3])
    end

    it "leaves a single group alone" do
      expect(described_class.balance_groups([[1, 2, 3]])).to eq([[1, 2, 3]])
    end
  end
end
