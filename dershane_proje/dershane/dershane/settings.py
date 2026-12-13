import os
from pathlib import Path

from django.core.exceptions import ImproperlyConfigured
from django.core.management.utils import get_random_secret_key

BASE_DIR = Path(__file__).resolve().parent.parent


def env_list(name):
    return [value.strip() for value in os.getenv(name, "").split(",") if value.strip()]


PUBLIC_DEMO = os.getenv("DERSHANE_PUBLIC_DEMO") == "1"
DEBUG = not PUBLIC_DEMO and os.getenv("DERSHANE_DEBUG", "1") == "1"
SECRET_KEY = os.getenv("DERSHANE_SECRET_KEY")
if not SECRET_KEY:
    if not DEBUG:
        raise ImproperlyConfigured("DERSHANE_SECRET_KEY tanımlanmalı.")
    SECRET_KEY = get_random_secret_key()

ALLOWED_HOSTS = ["127.0.0.1", "localhost", "10.0.2.2", "[::1]"]
ALLOWED_HOSTS += env_list("DERSHANE_ALLOWED_HOSTS")

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "ogrenci.apps.OgrenciConfig",
    "rest_framework",
    "corsheaders",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "corsheaders.middleware.CorsMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "dershane.demo_urls" if PUBLIC_DEMO else "dershane.urls"
TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]
WSGI_APPLICATION = "dershane.wsgi.application"

DATABASES = {
    "default": {
        "ENGINE": "mssql",
        "NAME": os.getenv("DERSHANE_DB_NAME", "dershane_db"),
        "HOST": os.getenv("DERSHANE_DB_HOST", "localhost"),
        "PORT": os.getenv("DERSHANE_DB_PORT", "1433"),
        "USER": os.getenv("DERSHANE_DB_USER", ""),
        "PASSWORD": os.getenv("DERSHANE_DB_PASSWORD", ""),
        "OPTIONS": {
            "driver": os.getenv("DERSHANE_DB_DRIVER", "ODBC Driver 18 for SQL Server"),
            "extra_params": os.getenv("DERSHANE_DB_EXTRA_PARAMS", ""),
        },
    },
}

AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator"},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

LANGUAGE_CODE = "en-us"
TIME_ZONE = "UTC"
USE_I18N = True
USE_TZ = True

STATIC_URL = "static/"
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": [
        "rest_framework.authentication.SessionAuthentication",
        "rest_framework.authentication.BasicAuthentication",
    ],
    "DEFAULT_PERMISSION_CLASSES": [
        "rest_framework.permissions.AllowAny",
    ],
}

EMAIL_BACKEND = "django.core.mail.backends.console.EmailBackend"
if os.getenv("DERSHANE_SMTP_HOST"):
    EMAIL_BACKEND = "django.core.mail.backends.smtp.EmailBackend"
EMAIL_HOST = os.getenv("DERSHANE_SMTP_HOST", "")
EMAIL_USE_SSL = os.getenv("DERSHANE_SMTP_SSL") == "1"
EMAIL_USE_TLS = os.getenv("DERSHANE_SMTP_TLS", "0" if EMAIL_USE_SSL else "1") == "1"
EMAIL_PORT = int(os.getenv("DERSHANE_SMTP_PORT", "465" if EMAIL_USE_SSL else "587"))
EMAIL_HOST_USER = os.getenv("DERSHANE_SMTP_USER", "")
EMAIL_HOST_PASSWORD = os.getenv("DERSHANE_SMTP_PASSWORD", "")
DEFAULT_FROM_EMAIL = os.getenv("DERSHANE_FROM_EMAIL", EMAIL_HOST_USER or "dershane@example.invalid")
EMAIL_TIMEOUT = 10

LOGIN_REDIRECT_URL = "/admin/"
LOGOUT_REDIRECT_URL = "/api-auth/login/"

CORS_URLS_REGEX = r"^/api/"
CORS_ALLOWED_ORIGINS = env_list("DERSHANE_CORS_ORIGINS")
if DEBUG:
    CORS_ALLOWED_ORIGINS += [
        "http://127.0.0.1:8080",
        "http://localhost:8080",
    ]

if PUBLIC_DEMO:
    if DATABASES["default"]["NAME"] != "dershane_demo":
        raise ImproperlyConfigured("Public demo için ayrı dershane_demo veritabanı gerekir.")
    if os.getenv("RENDER_EXTERNAL_HOSTNAME"):
        ALLOWED_HOSTS.append(os.environ["RENDER_EXTERNAL_HOSTNAME"])
    DATABASE_CONNECTION_POOLING = False
    DATABASES["default"]["OPTIONS"].update(connection_timeout=15, query_timeout=20)
    EMAIL_BACKEND = "django.core.mail.backends.dummy.EmailBackend"
    REST_FRAMEWORK["DEFAULT_RENDERER_CLASSES"] = ["rest_framework.renderers.JSONRenderer"]
