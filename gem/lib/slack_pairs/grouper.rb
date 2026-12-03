module SlackPairs
  # Splits members into randomized groups and rebalances them so nobody is left out.
  module Grouper
    module_function

    # @param members [Array<String>] user IDs, ex: ["U1234", "U2345", "U3456"]
    # @param group_size [Integer] maximum group size
    # @return [Array<Array<String>>] shuffled groups; the last may be short, ex: [["U2345", "U1234"], ["U3456"]]
    def group_members(members:, group_size:)
      return [] if members.empty?

      # With few members, halve the group size so we get at least two groups.
      group_size = (members.length / 2.0).ceil if members.length < group_size * 2
      members.shuffle.each_slice(group_size).to_a
    end

    # Folds a leftover single member into the previous pair.
    #
    # @example
    #   balance_pairs([[1, 2], [3]]) #=> [[1, 2, 3]]
    def balance_pairs(pairs)
      return pairs unless pairs.length > 1 && pairs.last.length == 1

      pairs[-2] << pairs.last.pop
      pairs.pop
      pairs
    end

    # Moves members from the biggest group to the smallest until sizes differ by at most one.
    #
    # @example
    #   balance_groups([[1, 2, 3, 4], [5, 6, 7, 8], [9]]) #=> [[1, 2, 3], [5, 6, 7], [9, 4, 8]]
    def balance_groups(groups)
      return groups if groups.length < 2

      biggest_group = groups.max_by(&:length)
      smallest_group = groups.min_by(&:length)

      if biggest_group.length - smallest_group.length > 1
        smallest_group << biggest_group.pop
        balance_groups(groups)
      end

      groups
    end
  end
end
