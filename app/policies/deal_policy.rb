class DealPolicy < ApplicationPolicy
  def index? = true

  def show?
    user.prudent? ||
      (user.investor? && record.investor_id == user.investor_id) ||
      (user.investee? && record.investee_id == user.investee_id)
  end

  def manage?
    user.prudent?
  end

  alias_method :create?, :manage?
  alias_method :update?, :manage?
  alias_method :destroy?, :manage?

  # Access-control layer: each role only ever sees its own records.
  class Scope < Scope
    def resolve
      if user.prudent?
        scope.all
      elsif user.investor?
        scope.where(investor_id: user.investor_id)
      elsif user.investee?
        scope.where(investee_id: user.investee_id)
      else
        scope.none
      end
    end
  end
end
