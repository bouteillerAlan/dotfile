# Floorp setup

- [ ] In `about:config`, set `floorp.browser.ssb.config` to `{"showToolbar":false}`
- [ ] In `about:config`, set `floorp.browser.ssb.enabled` to `false` to disable web-app installation
- [ ] In `about:preferences#privacy`, select **History > Remember history**
- [ ] Copy the CSS below into `chrome/userChrome.css` inside the active Floorp profile
- [ ] Restart Floorp to apply the CSS

## Square corners

The browser UI stylesheet is named `userChrome.css`, not `user.css`.
Find the active profile through `about:support` > **Profile Directory > Open Directory**.

Current stylesheet:
[file:///home/a2n/.config/floorp/d2u7xwdg.default-default/chrome/userChrome.css](file:///home/a2n/.config/floorp/d2u7xwdg.default-default/chrome/userChrome.css)

Copy of the custom CSS (excluding the default template comments):

```css
@charset "UTF-8";

@-moz-document url(chrome://browser/content/browser.xhtml) {
    *,
    *::before,
    *::after {
        border-radius: 0 !important;
    }
}
```
