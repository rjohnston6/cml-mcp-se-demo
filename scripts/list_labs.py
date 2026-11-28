"""List labs on the CML server using virl2_client. Verifies API connectivity."""

import os

from dotenv import load_dotenv
from virl2_client import ClientLibrary


def main() -> None:
    load_dotenv()
    ca = os.getenv("CML_CA_BUNDLE") or True
    client = ClientLibrary(
        os.environ["CML_URL"],
        os.environ["CML_USERNAME"],
        os.environ["CML_PASSWORD"],
        ssl_verify=ca,
    )
    for lab in client.all_labs():
        print(f"{lab.id}  {lab.title}  [{lab.state()}]")


if __name__ == "__main__":
    main()
