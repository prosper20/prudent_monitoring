require "test_helper"

class TransactionsForTest < ActiveSupport::TestCase
  setup do
    @investor_a = Investor.create!(name: "Investor A")
    @investor_b = Investor.create!(name: "Investor B")
    @investee = Investee.create!(name: "Alpha")
    @other_investee = Investee.create!(name: "Meridian")

    @deal_a = Deal.create!(investor: @investor_a, investee: @investee, reference: "A-1", commodity: "Sesame")
    @deal_b = Deal.create!(investor: @investor_b, investee: @other_investee, reference: "B-1", commodity: "Lithium")

    @prudent = User.create!(name: "P", email: "p@test.com", password: "password", role: :prudent)
    @investor_a_user = User.create!(name: "A", email: "a@test.com", password: "password", role: :investor, investor: @investor_a)
    @investee_user = User.create!(name: "C", email: "c@test.com", password: "password", role: :investee, investee: @investee)
  end

  test "prudent sees every transaction" do
    assert_equal [ @deal_a, @deal_b ].map(&:id).sort, TransactionsFor.call(@prudent).map(&:id).sort
  end

  test "an investor sees only their own investments" do
    deals = TransactionsFor.call(@investor_a_user)
    assert_includes deals, @deal_a
    assert_not_includes deals, @deal_b
  end

  test "an investee sees only their own business records" do
    deals = TransactionsFor.call(@investee_user)
    assert_includes deals, @deal_a
    assert_not_includes deals, @deal_b
  end
end
