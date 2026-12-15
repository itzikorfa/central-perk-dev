import unittest

from app import signup as s


class SignupTest(unittest.TestCase):
    def setUp(self):
        s.USERS.clear()

    def test_signup_ok(self):
        self.assertEqual(s.signup("a@b.com", "secret123456"), {"email": "a@b.com"})

    def test_bad_email(self):
        with self.assertRaises(ValueError):
            s.signup("nope", "secret123456")

    def test_duplicate(self):
        s.signup("a@b.com", "secret123456")
        with self.assertRaises(ValueError):
            s.signup("a@b.com", "other1234567")


if __name__ == "__main__":
    unittest.main()
