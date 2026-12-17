import pytest

from app import create_app, db


@pytest.fixture()
def client():
    app = create_app(
        {
            "TESTING": True,
            "SQLALCHEMY_DATABASE_URI": "sqlite://",
            "SQLALCHEMY_TRACK_MODIFICATIONS": False,
        }
    )

    with app.app_context():
        db.drop_all()
        db.create_all()

    with app.test_client() as test_client:
        yield test_client

    with app.app_context():
        db.session.remove()
        db.drop_all()


def test_health_endpoint(client):
    response = client.get("/health")

    assert response.status_code == 200
    assert response.get_json()["status"] == "healthy"


def test_create_and_retrieve_order(client):
    create_response = client.post(
        "/api/orders",
        json={
            "customer_name": "Test Customer",
            "product_name": "Laptop",
            "quantity": 2,
        },
    )

    assert create_response.status_code == 201
    order_id = create_response.get_json()["id"]

    get_response = client.get(f"/api/orders/{order_id}")
    assert get_response.status_code == 200
    assert get_response.get_json()["product_name"] == "Laptop"
    assert get_response.get_json()["quantity"] == 2


def test_create_order_rejects_invalid_payload(client):
    response = client.post(
        "/api/orders",
        json={
            "customer_name": "Test Customer",
            "product_name": "Laptop",
            "quantity": 0,
        },
    )

    assert response.status_code == 400


def test_update_order_status(client):
    created = client.post(
        "/api/orders",
        json={
            "customer_name": "Test Customer",
            "product_name": "Keyboard",
            "quantity": 1,
        },
    )
    order_id = created.get_json()["id"]

    response = client.patch(
        f"/api/orders/{order_id}/status",
        json={"status": "SHIPPED"},
    )

    assert response.status_code == 200
    assert response.get_json()["status"] == "SHIPPED"
