"""Call the entry point of ebrains-bucket-sync as its console script does, with an empty in-memory bucket.

Prints the arguments Python received and the exclude patterns the command
ended up with. PROBE_NO_EXPAND=1 calls the entry point with
windows_expand_args=False.
"""

import os
import sys

from ebrains_bucket_sync import cli


class MemoryStorage:
    def list_objects(self, bucket, prefix):
        return []

    def upload(self, bucket, object_name, local_path):
        raise AssertionError("A dry run uploads nothing.")

    def download(self, bucket, object_name, local_path, *, on_progress=None):
        raise AssertionError("A push downloads nothing.")

    def delete_object(self, bucket, object_name):
        raise AssertionError("A dry run deletes nothing.")


sync_to_bucket = cli.sync_to_bucket


def reporting_sync(local_folder, bucket, storage, options, **keywords):
    print(f"folder: {str(local_folder)!r}  bucket: {bucket!r}  prefix: {options.prefix!r}")
    print(f"exclude: {list(options.exclude)}", flush=True)
    return sync_to_bucket(local_folder, bucket, storage, options, **keywords)


cli.make_storage = MemoryStorage
cli.sync_to_bucket = reporting_sync
print(f"argv: {sys.argv[1:]}", flush=True)
if os.environ.get("PROBE_NO_EXPAND"):
    sys.exit(cli.main(windows_expand_args=False))
sys.exit(cli.main())
