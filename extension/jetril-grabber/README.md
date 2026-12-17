# Jetril Link Grabber 1.0.0

Collect links from a page in Chrome or Edge and review them in Jetril for Windows Preview 14.

1. Extract Jetril-Link-Grabber-1.0.0.zip into a permanent folder. Keep that folder after installation.
2. Open chrome://extensions or edge://extensions and enable Developer mode.
3. Click **Load unpacked** and choose the extracted folder containing manifest.json. Pin Jetril Link Grabber.
4. Visit a normal web page. Optionally highlight a group of links before clicking the extension. Highlighted links start selected.
5. Search or filter by file type. Tick individual links or **Select shown**. Only checked links in the current view are exported.
6. Click **Copy for Jetril**, switch to the Jetril dashboard and press **Ctrl+V**. Review the batch before starting it. Alternatively, save a .txt file and drag it onto Jetril for web links.

The popup scans the top page on demand. It reads hyperlinks, visible web addresses and BitTorrent v1 magnet links. File types are inferred from names. Scroll to load more content before scanning. Rescanning or closing the popup clears the selection.

The scan stops collecting at 5,000 distinct links or roughly four million URL characters. Individual addresses longer than 16,384 characters are ignored. Browser settings pages and embedded frames are outside its scope. A link can lead to a web page, require verification or expire. The extension does not resolve protected links or send cookies to Jetril.

The extension uses activeTab and scripting to read the current page when invoked, and clipboardWrite for copying. It makes no network requests. Review exported links before sharing since URLs can contain private tokens.

## Development

From the repository root, install Python Playwright and its Chromium browser. Run python tools/test-jetril-link-grabber.py. The test uses a temporary copy with access to an intercepted fixture and a simulated clipboard. For a manual check, load the original folder, click the toolbar icon on a regular website and paste a selected link into Jetril.

Distributed under the included GPL license.
