require "rails_helper"

RSpec.describe "Admin users" do
  let(:admin) { create(:user, :admin) }
  let!(:member) { create(:user, email: "target@example.com") }

  it "lists users for admins, with search" do
    sign_in admin
    get admin_users_path, params: { q: "target" }
    expect(response.body).to include("target@example.com")
  end

  it "keeps members out" do
    sign_in member
    get admin_users_path
    expect(response).to redirect_to(root_path)
  end

  it "lets an admin suspend a member and records it in the audit trail" do
    sign_in admin
    expect { patch admin_user_path(member, status: "suspended") }.to change { member.reload.status }.to("suspended")
    expect(member.audits.last.audited_changes).to include("status")
  end

  it "stops admins changing their own status" do
    sign_in admin
    patch admin_user_path(admin, status: "banned")
    expect(admin.reload.status).to eq("active")
  end

  it "stops moderators acting on admins" do
    sign_in create(:user, role: :moderator)
    patch admin_user_path(admin, status: "banned")
    expect(admin.reload.status).to eq("active")
  end

  it "rejects unknown statuses" do
    sign_in admin
    patch admin_user_path(member, status: "deleted")
    expect(member.reload.status).to eq("active")
  end
end
