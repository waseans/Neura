from django.test import TestCase
from django.contrib.auth import get_user_model
from rest_framework.test import APIClient
from rest_framework import status

User = get_user_model()

class AuthenticationFlowTests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.signup_url = "/auth/signup/"
        self.login_url = "/auth/login/"
        self.profile_url = "/auth/profile/"  # protected endpoint we’ll test

        self.user_data = {
            "username": "testuser",
            "email": "test@example.com",
            "phone_number": "1234567890",  # 👈 required field
            "password": "testpassword123",
            "password2": "testpassword123"
        }


    def test_full_authentication_flow(self):
        # 1. Signup
        response = self.client.post(self.signup_url, self.user_data, format="json")
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertIn("username", response.data)

        # 2. Login
        response = self.client.post(self.login_url, {
            "username": self.user_data["username"],
            "password": self.user_data["password"]
        }, format="json")

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn("access", response.data)
        self.assertIn("refresh", response.data)

        access_token = response.data["access"]

        # 3. Access protected route with JWT
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {access_token}")
        response = self.client.get(self.profile_url)

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data["username"], self.user_data["username"])
