import Component from "@glimmer/component";
import { service } from "@ember/service";
import { translateSize } from "discourse/lib/avatar-utils";
import { getURLWithCDN } from "discourse/lib/get-url";
import DLightDarkImg from "discourse/ui-kit/d-light-dark-img";
import avatar from "discourse/ui-kit/helpers/d-avatar";

export default class TopicCardAvatar extends Component {
  @service siteSettings;

  get usesSystemLogo() {
    const logo = this.siteSettings.site_logo_small_url;
    return (
      this.args.user?.id === -1 &&
      logo &&
      new URL(
        getURLWithCDN(this.args.user.avatar_template),
        window.location.origin
      ).href === new URL(getURLWithCDN(logo), window.location.origin).href
    );
  }

  get lightImg() {
    const size = translateSize(this.args.imageSize);
    return {
      url: this.args.user.avatar_template,
      width: size,
      height: size,
    };
  }

  get darkImg() {
    return {
      ...this.lightImg,
      url: this.siteSettings.site_logo_small_dark_url,
    };
  }

  <template>
    {{#if this.usesSystemLogo}}
      <DLightDarkImg
        @lightImg={{this.lightImg}}
        @darkImg={{this.darkImg}}
        class="avatar"
        title={{@user.username}}
        ...attributes
      />
    {{else}}
      {{avatar @user imageSize=@imageSize}}
    {{/if}}
  </template>
}
