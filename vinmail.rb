class Vinmail < Formula
  desc "Interactive Bash-based CLI mail client for msmtp with multi-account management, attachments, and GPG support"
  homepage "https://github.com/VintellX/vinmail"

  stable do
    url "https://github.com/VintellX/vinmail/archive/refs/tags/v1.2.1.tar.gz"
    sha256 "d3ecd2d44da96ad2eaf99c7cac8c84129363d7386196e043c994200df9c6e502"
  end

  head do
    url "https://github.com/VintellX/vinmail.git", :branch => "master"
  end

  depends_on "msmtp"

  uses_from_macos "bash"

  on_linux do
    depends_on "bash"
  end

  def install
    # fix LIB path to be relative so it works on any system
    # regardless of prefix (/opt/homebrew, /usr/local, etc.)
    inreplace "usr/bin/vinmail",
      'LIB="/usr/lib/vinmail"',
      'LIB="$(dirname "$(realpath "$0" 2>/dev/null || echo "$0")")/../lib/vinmail"'

    # fix TEMPLATE_DIR path in core.sh for the same reason
    inreplace "usr/lib/vinmail/core.sh",
      'TEMPLATE_DIR="/usr/share/vinmail"',
      'TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../share/vinmail" 2>/dev/null && pwd || echo "/usr/share/vinmail")"'

    # entry point
    bin.install "usr/bin/vinmail"

    # modules
    (lib/"vinmail").install "usr/lib/vinmail/core.sh"
    (lib/"vinmail").install "usr/lib/vinmail/ui.sh"
    (lib/"vinmail").install "usr/lib/vinmail/accounts.sh"
    (lib/"vinmail").install "usr/lib/vinmail/compose.sh"
    (lib/"vinmail").install "usr/lib/vinmail/drafts.sh"
    (lib/"vinmail").install "usr/lib/vinmail/reply.sh"

    # shared data (config template adn mailrc)
    (share/"vinmail").install "usr/share/vinmail/account.conf.template"
    (share/"vinmail").install "usr/share/vinmail/mailrc"

    # man 
    man1.install "usr/share/man/man1/vinmail.1"

    # license
    (share/"licenses/vinmail").install "LICENSE"
  end

  def caveats
    <<~EOS
      VinMail uses msmtp as its SMTP transport.

      For GPG password encryption and mail signing:
        brew install gnupg

      For accurate MIME type detection on attachments:
        brew install file

      Your mail data is stored in:
        ~/.local/share/vinmail/

      Your active account config is symlinked to:
        ~/.msmtprc

      On first run VinMail will seed:
        ~/.mailrc

      To read manual:
        man vinmail

      To get started:
        vinmail
    EOS
  end

  test do
    assert_predicate bin/"vinmail", :exist?
    assert_predicate bin/"vinmail", :executable?

    assert_predicate lib/"vinmail/core.sh",     :exist?
    assert_predicate lib/"vinmail/ui.sh",       :exist?
    assert_predicate lib/"vinmail/accounts.sh", :exist?
    assert_predicate lib/"vinmail/compose.sh",  :exist?
    assert_predicate lib/"vinmail/drafts.sh",   :exist?
    assert_predicate lib/"vinmail/reply.sh",    :exist?

    assert_predicate share/"vinmail/account.conf.template", :exist?
    assert_predicate share/"vinmail/mailrc",                :exist?

    assert_match "dirname", (bin/"vinmail").read
  end
end
