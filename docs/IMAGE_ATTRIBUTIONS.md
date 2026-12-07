# Image Attributions (Seed Dataset)

All seeded demo listing photos and demo user avatars in `backend/app/seed.py` are loaded from **Unsplash** under the [Unsplash License](https://unsplash.com/license) (free to use for commercial and non-commercial purposes without requiring permission; attribution recorded here for transparency and portfolio hygiene).

| Category | Photo ID(s) | Source URL |
| --- | --- | --- |
| **Electronics** | `1517336714731-489689fd1ca8`, `1611186871348-b1ce696e52c9`, `1505740420928-5e560c06d30e`, `1583394838336-acd977736f90`, `1511707171634-5f897ff02aa9`, `1592899677977-9c10ca588bbd`, `1516035069371-29a1b244cc32`, `1502920917128-1aa500764cbd`, `1608043152269-423dbba4e7e1`, `1527443224154-c4a3942d3acf` | `https://unsplash.com` |
| **Furniture** | `1555041469-a586c61ea9bc`, `1540574163026-643ea20ade25`, `1518455027359-f3f8164ba6bd`, `1497366216548-37526070297c`, `1580480055273-228ff5388ef8`, `1615066390971-03e4e1c36ddf`, `1594620302200-9a762244a156`, `1505693416388-ac5ce068fe85` | `https://unsplash.com` |
| **Clothes** | `1591047139829-d91aecb6caea`, `1542291026-7eec264c27ff`, `1560769629-975ec94e6a86`, `1521572163474-6864f9cf17ab`, `1539533018447-63fcce2678e3`, `1576995853123-5a10305d93c0`, `1608256246200-53e635b5b65f` | `https://unsplash.com` |
| **Home & Kitchen** | `1517668808822-9ebb02f2a0e6`, `1495474472287-4d71bcdd2085`, `1584990347449-a69e4f5843f2`, `1514228742587-6b1558fcf93a`, `1507473885765-e6ed057f782c`, `1558317374-067fb5f30001`, `1504148455328-c376907d081c` | `https://unsplash.com` |
| **Accessories** | `1523275335684-37898b6baf30`, `1524805444758-089113d48a6d`, `1553062407-98eeb64c6a62`, `1511499767150-a48a237f0083`, `1627123424574-724758594e93`, `1548036328-c9fa89d128fa`, `1508685096489-7aacd43bd3b1` | `https://unsplash.com` |
| **Sports** | `1485965120184-e220f721d03e`, `1532298229144-0ec0c57515c7`, `1517836357463-d25dfeac3438`, `1544367567-0f2fcb009e0b`, `1504280390367-361c6d9f38f4`, `1554068865-24cecd4e34b8`, `1602143407151-7111542de6e8` | `https://unsplash.com` |
| **Vehicles** | `1549317661-bd32c8ce0db2`, `1494976388531-d1058494cdd8`, `1590362891991-f776e747a588`, `1558981403-c5f9899a28bc`, `1571068316344-75bc76f77890`, `1558981806-ec527fa84c39`, `1533473359331-0135ef1b58bf` | `https://unsplash.com` |
| **Other** | `1510915361894-db8b60106cb1`, `1539375665275-f9de415ef9ac`, `1579783902614-a3fb3927b6a5`, `1519689680058-324335c77eba`, `1520523839897-bd0b52f945a0`, `1512820790803-83ca734da794` | `https://unsplash.com` |
| **Demo Avatars** | `1535713875002-d1d0cf377fde`, `1507003211169-0a1dd7228f2d`, `1494790108377-be9c29b29330`, `1500648767791-00dcc994a43e`, `1544005313-94ddf0286df2` | `https://unsplash.com` |

User-uploaded images in live environments are stored in the configured S3/R2/Supabase bucket (or local `/media` folder in development) and are deleted when the owning listing or image is removed.
