# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User::HasSettings do
  let(:user) { Fabricate(:user) }

  describe 'engagement features (AB 1709)' do
    before do
      user.settings['web.auto_play'] = true
      user.settings['web.endless_scroll'] = true
    end

    it 'defaults both settings to off' do
      fresh = Fabricate(:user)

      expect(fresh.settings['web.auto_play']).to be false
      expect(fresh.settings['web.endless_scroll']).to be false
    end

    context 'when the user is not age-verified' do
      it 'reports the features as off regardless of stored preference' do
        expect(user.setting_auto_play_gif).to be false
        expect(user.setting_endless_scroll).to be false
      end
    end

    context 'when the user is age-verified' do
      before { allow(user).to receive(:engagement_features_available?).and_return(true) }

      it 'honors the stored preference' do
        expect(user.setting_auto_play_gif).to be true
        expect(user.setting_endless_scroll).to be true
      end
    end
  end
end
