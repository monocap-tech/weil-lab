import hashlib
import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))

import coupled_shell_parallel as controller


class ParallelControllerTest(unittest.TestCase):
    def test_exact_partition(self):
        shards = controller.verify_plan()
        self.assertEqual([x["hi"] - x["lo"] for x in shards[:8]], [508] * 6 + [507, 507])
        self.assertEqual(shards[0]["lo"], 34)
        self.assertEqual(shards[7]["hi"], 4096)
        self.assertEqual(sum(x["fibers"] for x in shards), 8124)
        matrix = json.dumps(shards, sort_keys=True, separators=(",", ":"))
        self.assertEqual(len(hashlib.sha256(matrix.encode()).hexdigest()), 64)

    def test_rejects_partition_gap(self):
        shards = controller.plan()
        shards[1]["lo"] += 1
        with self.assertRaises(AssertionError):
            controller.verify_plan(shards)

    def test_asset_name_binds_source_witness_and_range(self):
        self.assertEqual(
            controller.asset_name("refined", 542, 558),
            "c27-06-816d2766f20d-refined-0542-0558.zip",
        )

    def test_controller_producer_is_bound_to_exact_script_digest(self):
        for producer, digest in controller.PRIOR_CONTROLLER_SCRIPT_SHA256S.items():
            controller.validate_controller_identity(producer, digest)
            for other_digest in controller.PRIOR_CONTROLLER_SCRIPT_SHA256S.values():
                if other_digest != digest:
                    with self.assertRaises(AssertionError):
                        controller.validate_controller_identity(producer, other_digest)

        with self.assertRaises(AssertionError):
            controller.validate_controller_identity(
                "unknown-producer",
                next(iter(controller.PRIOR_CONTROLLER_SCRIPT_SHA256S.values())),
            )

    def test_current_controller_identity_is_bound_to_current_script(self):
        controller.validate_controller_identity(
            controller.CONTROLLER_COMMIT, controller.sha256(controller.__file__)
        )

    def test_source_preflight(self):
        result = controller.preflight()
        self.assertEqual(result["status"], "PASS_C27_06_PARALLEL_CONTROLLER_PREFLIGHT")
        self.assertEqual(result["states"]["coarse"]["next_j"], 34)
        self.assertEqual(result["states"]["refined"]["next_j"], 34)
        self.assertTrue(result["no_dispatch"])
        self.assertTrue(result["no_proposition_promotion"])


if __name__ == "__main__":
    unittest.main()
