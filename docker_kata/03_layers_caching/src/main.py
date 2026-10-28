"""Uses a third-party package installed from requirements.txt."""

import humanize

print(f"Image layers are cached; this file changed {humanize.naturaltime(90)}.")
print(f"A 52 MB image is {humanize.naturalsize(52_000_000)}.")
