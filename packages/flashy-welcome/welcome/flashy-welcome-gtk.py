#!/usr/bin/env python3
"""Flashy Welcome GTK app (POC)

Displays simple layout previews and offers actions to apply a layout or install recommended apps.
"""
import os
import shutil
import subprocess
import sys

try:
    import gi
    gi.require_version('Gtk', '3.0')
    from gi.repository import Gtk, GdkPixbuf, Gdk
except Exception:
    # If GTK isn't available, fall back to a CLI summary
    print("Flashy Welcome (GUI not available). Run with a desktop session to see the full UI.")
    sys.exit(0)


class WelcomeWindow(Gtk.Window):
    def __init__(self):
        super().__init__(title="Welcome to Flashy")
        self.set_border_width(12)
        self.set_default_size(800, 480)
        # try to set application icon if mascot is available
        mast_path = self.asset_path('mascot.svg')
        try:
            ico = GdkPixbuf.Pixbuf.new_from_file_at_scale(mast_path, 64, 64, True)
            self.set_icon(ico)
        except Exception:
            pass

        # Top-level stack + switcher for multi-step wizard
        main_v = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        self.add(main_v)

        stack = Gtk.Stack()
        stack.set_transition_type(Gtk.StackTransitionType.SLIDE_LEFT_RIGHT)
        stack.set_transition_duration(200)

        switcher = Gtk.StackSwitcher()
        switcher.set_stack(stack)
        main_v.pack_start(switcher, False, False, 0)

        # Page: Welcome
        page_welcome = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
        # Mascot and title
        mast_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
        mast_img = Gtk.Image()
        mast_path = self.asset_path('mascot.svg')
        try:
            pb = GdkPixbuf.Pixbuf.new_from_file_at_scale(mast_path, 96, 96, True)
            mast_img.set_from_pixbuf(pb)
        except Exception:
            pass
        mast_box.pack_start(mast_img, False, False, 0)
        lbl = Gtk.Label()
        lbl.set_markup('<span size="xx-large"><b>Welcome to Flashy</b></span>')
        mast_box.pack_start(lbl, False, False, 0)
        page_welcome.pack_start(mast_box, False, False, 6)
        desc = Gtk.Label(label="A polished, modern-retro dark desktop.")
        page_welcome.pack_start(desc, False, False, 6)
        start_btn = Gtk.Button(label="Get started")
        start_btn.connect('clicked', lambda *_: stack.set_visible_child_name('layout'))
        page_welcome.pack_start(start_btn, False, False, 6)

        # Page: Layout
        page_layout = Gtk.Box(spacing=12, orientation=Gtk.Orientation.HORIZONTAL)
        # Left: preview
        self.preview = Gtk.Image()
        self.preview.set_pixel_size(360)
        page_layout.pack_start(self.preview, False, False, 0)

        # Right: controls
        vbox = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        page_layout.pack_start(vbox, True, True, 0)

        # Single preset mode: Flashy (modern retro dark) — only one layout is provided
        self.selected_layout = 'flashy'
        preview_file = 'preview-flashy.svg'
        try:
            pb = GdkPixbuf.Pixbuf.new_from_file_at_scale(self.asset_path(preview_file), 360, 200, True)
            self.preview.set_from_pixbuf(pb)
            try:
                self.preview.get_style_context().add_class('flashy-preview')
            except Exception:
                pass
        except Exception:
            self.preview.set_from_icon_name('preferences-desktop-theme', Gtk.IconSize.DIALOG)
        # brief descriptive blurb
        desc_label = Gtk.Label()
        desc_label.set_markup('<b>Flashy — Modern Retro</b>\nA single, dark-only modern-retro theme with neon green text, purple accents, and warm highlights.')
        desc_label.set_justify(Gtk.Justification.LEFT)
        vbox.pack_start(desc_label, False, False, 6)

        # Accent color swatch (styled via theme CSS)
        swatch = Gtk.EventBox()
        swatch.set_size_request(80, 40)
        try:
            # prefer CSS-based styling; add a semantic class the theme can target
            swatch.get_style_context().add_class('flashy-swatch')
            swatch.set_tooltip_text('Accent color')
        except Exception:
            pass
        vbox.pack_start(swatch, False, False, 0)

        apply_btn = Gtk.Button(label="Apply Flashy preset")
        apply_btn.connect("clicked", self.on_apply)
        apply_btn.set_tooltip_text("Apply the single Flashy preset to your current session")
        apply_btn.get_style_context().add_class('flashy-apply-btn')
        vbox.pack_start(apply_btn, False, False, 0)

        # Telemetry opt-in
        self.telemetry_check = Gtk.CheckButton(label="Help improve Flashy (telemetry opt-in)")
        self.telemetry_check.set_active(False)
        vbox.pack_start(self.telemetry_check, False, False, 0)

        # Apply defaults for new users (system-wide)
        self.apply_global_check = Gtk.CheckButton(label="Apply defaults for new users (system-wide)")
        self.apply_global_check.set_active(False)
        vbox.pack_start(self.apply_global_check, False, False, 0)

        # Single dark-only preset: no dark-mode toggle displayed

        nav = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        back = Gtk.Button(label="Back")
        back.connect('clicked', lambda *_: stack.set_visible_child_name('welcome'))
        nav.pack_start(back, False, False, 0)
        nextp = Gtk.Button(label="Next")
        nextp.connect('clicked', lambda *_: stack.set_visible_child_name('apps'))
        nav.pack_end(nextp, False, False, 0)
        vbox.pack_end(nav, False, False, 0)

        # Page: Recommended apps
        page_apps = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        apps_label = Gtk.Label(label="Recommended apps — select what you'd like to install:")
        page_apps.pack_start(apps_label, False, False, 0)
        scrolled = Gtk.ScrolledWindow()
        scrolled.set_policy(Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC)
        box_apps = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6)
        scrolled.add(box_apps)
        page_apps.pack_start(scrolled, True, True, 0)

        # load recommended lists if available (distro packages + Flatpak)
        self._install_map = {}
        loaded = False
        try:
            if os.path.exists('/usr/share/flashy/software/recommended.list'):
                with open('/usr/share/flashy/software/recommended.list', 'r') as f:
                    for line in f:
                        pkg = line.strip()
                        if pkg:
                            label = pkg
                            cb = Gtk.CheckButton(label=label)
                            box_apps.pack_start(cb, False, False, 0)
                            self._install_map[label] = f"pacman:{pkg}"
                            loaded = True
            if os.path.exists('/usr/share/flashy/software/recommended.flatpak'):
                with open('/usr/share/flashy/software/recommended.flatpak', 'r') as f:
                    for line in f:
                        app = line.strip()
                        if app:
                            label = f"{app} (Flatpak)"
                            cb = Gtk.CheckButton(label=label)
                            box_apps.pack_start(cb, False, False, 0)
                            self._install_map[label] = f"flatpak:{app}"
                            loaded = True
        except Exception:
            pass
        if not loaded:
            box_apps.pack_start(Gtk.Label(label="Recommended list not available."), False, False, 0)

        # keep reference for install action
        self.box_apps = box_apps

        apps_nav = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        apps_back = Gtk.Button(label="Back")
        apps_back.connect('clicked', lambda *_: stack.set_visible_child_name('layout'))
        apps_nav.pack_start(apps_back, False, False, 0)
        install_btn = Gtk.Button(label="Install Selected")
        install_btn.connect('clicked', self.on_install_selected)
        apps_nav.pack_end(install_btn, False, False, 0)
        page_apps.pack_end(apps_nav, False, False, 0)

        # Page: Finish
        page_finish = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        done = Gtk.Label()
        done.set_markup('<span size="large">All set — enjoy Flashy!</span>')
        page_finish.pack_start(done, True, True, 0)
        finish_btn = Gtk.Button(label="Close")
        finish_btn.connect('clicked', lambda *_: Gtk.main_quit())
        page_finish.pack_start(finish_btn, False, False, 0)

        # Add pages to stack
        stack.add_titled(page_welcome, 'welcome', 'Welcome')
        stack.add_titled(page_layout, 'layout', 'Layout')
        stack.add_titled(page_apps, 'apps', 'Recommended')
        stack.add_titled(page_finish, 'finish', 'Finish')

        main_v.pack_start(stack, True, True, 0)
        # center the window when shown
        self.set_position(Gtk.WindowPosition.CENTER)

        # keyboard accelerator: Enter applies the current selection
        try:
            self.connect('key-press-event', self.on_keypress)
        except Exception:
            pass

        # Initialize layout preview
        self.on_layout_changed(None)

    def asset_path(self, filename):
        # Search shared welcome assets, mascot assets, then local development assets
        candidates = [
            os.path.join('/usr/share/backgrounds/flashy', filename),
            os.path.join('/usr/share/flashy/layouts', filename),
            os.path.join('/usr/share/flashy/welcome', filename),
            os.path.join('/usr/share/flashy/mascot', filename),
            os.path.join(os.path.dirname(__file__), 'assets', filename),
        ]
        for path in candidates:
            if os.path.exists(path):
                return path
        # fallback: point at the canonical backgrounds location so wallpaper lookups resolve
        return os.path.join('/usr/share/backgrounds/flashy', filename)

    # Single-preset mode: no thumbnail helpers, no dark-toggle logic.
    def on_layout_changed(self, *_):
        # no-op in single-preset mode (kept for compatibility)
        return

    def on_apply(self, *_):
        # Single preset: always apply the 'flashy' layout
        layout = getattr(self, 'selected_layout', 'flashy')
        # Prefer the all-in-one applier when available to immediately show wallpaper/terminal/etc
        if shutil.which('flashy-apply-all'):
            args = ['flashy-apply-all', '--layout', layout, '--wallpaper', 'splash.png', '--terminal', 'alacritty']
            if getattr(self, 'apply_global_check', None) is not None and self.apply_global_check.get_active():
                if os.geteuid() == 0:
                    args.append('--system')
                else:
                    dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Require root")
                    dialog.format_secondary_text("To apply defaults for new users system-wide, run the installer or run flashy-apply-all --system as root.")
                    dialog.run(); dialog.destroy()
            try:
                subprocess.Popen(args)
                dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Preset applied")
                dialog.format_secondary_text("Applied Flashy preset to the current session.")
                dialog.run(); dialog.destroy()
            except Exception:
                # fallback to the layout-only helper
                if shutil.which('flashy-apply-layout'):
                    subprocess.Popen(['flashy-apply-layout', layout])
        elif shutil.which('flashy-apply-layout'):
            subprocess.Popen(['flashy-apply-layout', layout])
            dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Layout applied")
            dialog.format_secondary_text("Applied layout: %s" % layout)
            dialog.run(); dialog.destroy()
        else:
            dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Action")
            dialog.format_secondary_text("No applier available. Install flashy-appearance or flashy-apply-all.")
            dialog.run(); dialog.destroy()

    def on_install(self, *_):
        if shutil.which('flashy-software'):
            subprocess.Popen(['flashy-software'])
        else:
            dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Install")
            dialog.format_secondary_text("flashy-software not available. Install flashy-software to enable one-click installs.")
            dialog.run()
            dialog.destroy()

    def on_import(self, *_):
        chooser = Gtk.FileChooserDialog(title="Import settings", parent=self, action=Gtk.FileChooserAction.OPEN)
        chooser.add_buttons(Gtk.STOCK_CANCEL, Gtk.ResponseType.CANCEL, "Import", Gtk.ResponseType.OK)
        resp = chooser.run()
        if resp == Gtk.ResponseType.OK:
            path = chooser.get_filename()
            chooser.destroy()
            if shutil.which('dconf'):
                try:
                    subprocess.check_call(['dconf', 'load', '/'], stdin=open(path, 'rb'))
                    dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Import complete")
                    dialog.format_secondary_text("Settings imported from %s" % path)
                    dialog.run()
                    dialog.destroy()
                except Exception as e:
                    dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.ERROR, Gtk.ButtonsType.OK, "Import failed")
                    dialog.format_secondary_text(str(e))
                    dialog.run(); dialog.destroy()
            else:
                dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Import not available")
                dialog.format_secondary_text("dconf not available on this system. Cannot import settings.")
                dialog.run(); dialog.destroy()

    def on_install_selected(self, *_):
        # Collect checked apps and display an install hint (non-destructive)
        # Build a list of install targets and hand them to flashy-software
        # (selection collection and validation happens below)

        # Ask user whether to run installer or copy command
        selected = []
        for widget in getattr(self, 'box_apps', []).get_children():
            if isinstance(widget, Gtk.CheckButton) and widget.get_active():
                lbl = widget.get_label()
                target = self._install_map.get(lbl)
                if target:
                    selected.append((lbl, target))
        if not selected:
            dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "No selection")
            dialog.format_secondary_text("No recommended apps selected.")
            dialog.run(); dialog.destroy()
            return
        # Build human readable preview and per-backend lists
        cmd_preview = [lbl for lbl, _ in selected]
        selections = [t for _, t in selected]
        pac = [s.split(':', 1)[1] for s in selections if s.startswith('pacman:')]
        flat = [s.split(':', 1)[1] for s in selections if s.startswith('flatpak:')]

        dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.QUESTION, Gtk.ButtonsType.NONE, "Install recommended apps")
        dialog.format_secondary_text("Install the selected apps?\nSelected: %s" % ', '.join(cmd_preview))
        dialog.add_button("Install now", 2)
        dialog.add_button("Copy command", 3)
        dialog.add_button(Gtk.STOCK_CANCEL, Gtk.ResponseType.CANCEL)
        resp = dialog.run()
        dialog.destroy()
        if resp == 2:
            # Invoke flashy-software to perform best-effort installs
            try:
                subprocess.Popen(['flashy-software', '--install'] + selections)
            except Exception:
                info = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Installer failed")
                info.format_secondary_text("Could not launch flashy-software to perform installs. Copy the command and run it manually.")
                info.run(); info.destroy()
        elif resp == 3:
            try:
                clipboard = Gtk.Clipboard.get(Gdk.SELECTION_CLIPBOARD)
                clipboard.set_text(' '.join(['flashy-software --install'] + selections), -1)
                info = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Copied")
                info.format_secondary_text("Install command copied to clipboard")
                info.run(); info.destroy()
            except Exception:
                info = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Install command")
                info.format_secondary_text('flashy-software --install ' + ' '.join(selections))
                info.run(); info.destroy()

    def on_apply_wallpaper(self, *_):
        wp = self.asset_path('splash.png')
        if not os.path.exists(wp):
            dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Wallpaper")
            dialog.format_secondary_text("No wallpaper asset available in /usr/share/backgrounds/flashy/")
            dialog.run(); dialog.destroy();
            return
        # Try GNOME gsettings first
        if shutil.which('gsettings'):
            try:
                subprocess.check_call(['gsettings', 'set', 'org.gnome.desktop.background', 'picture-uri', 'file://' + wp])
                dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Wallpaper applied")
                dialog.format_secondary_text("Applied wallpaper: %s" % wp)
                dialog.run(); dialog.destroy();
                return
            except Exception:
                pass
        # otherwise, notify
        dialog = Gtk.MessageDialog(self, 0, Gtk.MessageType.INFO, Gtk.ButtonsType.OK, "Wallpaper")
        dialog.format_secondary_text("Could not apply wallpaper automatically. File is at: %s" % wp)
        dialog.run(); dialog.destroy()

    def on_finish(self, *_):
        # Persist telemetry preference to per-user config and apply selected settings
        cfgdir = os.path.join(os.environ.get('XDG_CONFIG_HOME', os.path.join(os.path.expanduser('~'), '.config')), 'flashy')
        os.makedirs(cfgdir, exist_ok=True)
        cfgfile = os.path.join(cfgdir, 'settings.conf')

        # Single preset: use the 'flashy' layout
        layout = getattr(self, 'selected_layout', 'flashy')
        wallpaper = 'splash.png'
        terminal = 'alacritty'

        with open(cfgfile, 'w') as f:
            f.write('telemetry=%s\n' % ('true' if self.telemetry_check.get_active() else 'false'))
            f.write('layout=%s\n' % (layout or ''))
            f.write('wallpaper=%s\n' % wallpaper)
            f.write('terminal=%s\n' % terminal)
            f.write('dark=true\n')

        # Apply settings via flashy-apply-all if available (best-effort)
        try:
            args = ['flashy-apply-all', '--layout', layout, '--wallpaper', wallpaper, '--terminal', terminal, '--plymouth']
            if getattr(self, 'apply_global_check', None) is not None and self.apply_global_check.get_active():
                args += ('--system',)
            subprocess.Popen(args)
        except Exception:
            pass

        # mark wizard run
        flag_dir = os.path.join(os.environ.get('XDG_CONFIG_HOME', os.path.join(os.path.expanduser('~'), '.config')), 'flashy')
        os.makedirs(flag_dir, exist_ok=True)
        open(os.path.join(flag_dir, 'welcome.ran'), 'a').close()
        Gtk.main_quit()

    def on_keypress(self, widget, event):
        try:
            key = Gdk.keyval_name(event.keyval)
            if key in ('Return', 'KP_Enter'):
                self.on_apply()
                return True
        except Exception:
            pass
        return False


def main():
    app = WelcomeWindow()
    app.connect('destroy', Gtk.main_quit)
    app.show_all()
    Gtk.main()


if __name__ == '__main__':
    main()
