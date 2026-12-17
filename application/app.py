import os
from datetime import datetime, timezone

from flask import Flask, jsonify, request
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy import text

db = SQLAlchemy()


class Order(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    customer_name = db.Column(db.String(120), nullable=False)
    product_name = db.Column(db.String(120), nullable=False)
    quantity = db.Column(db.Integer, nullable=False)
    status = db.Column(db.String(30), nullable=False, default="PENDING")
    created_at = db.Column(
        db.DateTime(timezone=True),
        nullable=False,
        default=lambda: datetime.now(timezone.utc),
    )

    def to_dict(self):
        return {
            "id": self.id,
            "customer_name": self.customer_name,
            "product_name": self.product_name,
            "quantity": self.quantity,
            "status": self.status,
            "created_at": self.created_at.isoformat(),
        }


def create_app(test_config=None):
    app = Flask(__name__)
    app.config.update(
        SQLALCHEMY_DATABASE_URI=os.getenv(
            "DATABASE_URL", "sqlite:///orders.db"
        ),
        SQLALCHEMY_TRACK_MODIFICATIONS=False,
    )

    if test_config:
        app.config.update(test_config)

    db.init_app(app)

    @app.get("/")
    def index():
        return jsonify(
            service="order-management-api",
            message="AWS Three-Tier Order Management System",
        )

    @app.get("/health")
    def health():
        try:
            db.session.execute(text("SELECT 1"))
            return jsonify(status="healthy", database="connected"), 200
        except Exception:
            db.session.rollback()
            app.logger.exception("Database health check failed")
            return jsonify(status="unhealthy", database="unavailable"), 503

    @app.post("/api/orders")
    def create_order():
        payload = request.get_json(silent=True) or {}
        customer_name = str(payload.get("customer_name", "")).strip()
        product_name = str(payload.get("product_name", "")).strip()

        try:
            quantity = int(payload.get("quantity", 0))
        except (TypeError, ValueError):
            quantity = 0

        if not customer_name or not product_name or quantity <= 0:
            return jsonify(
                error=(
                    "customer_name, product_name, and a positive "
                    "quantity are required"
                )
            ), 400

        order = Order(
            customer_name=customer_name,
            product_name=product_name,
            quantity=quantity,
        )
        db.session.add(order)
        db.session.commit()
        return jsonify(order.to_dict()), 201

    @app.get("/api/orders")
    def list_orders():
        orders = Order.query.order_by(Order.id.desc()).all()
        return jsonify([order.to_dict() for order in orders]), 200

    @app.get("/api/orders/<int:order_id>")
    def get_order(order_id):
        order = db.session.get(Order, order_id)
        if order is None:
            return jsonify(error="order not found"), 404
        return jsonify(order.to_dict()), 200

    @app.patch("/api/orders/<int:order_id>/status")
    def update_order_status(order_id):
        order = db.session.get(Order, order_id)
        if order is None:
            return jsonify(error="order not found"), 404

        payload = request.get_json(silent=True) or {}
        status = str(payload.get("status", "")).strip().upper()
        allowed_statuses = {"PENDING", "PROCESSING", "SHIPPED", "CANCELLED"}

        if status not in allowed_statuses:
            return jsonify(
                error=f"status must be one of: {', '.join(sorted(allowed_statuses))}"
            ), 400

        order.status = status
        db.session.commit()
        return jsonify(order.to_dict()), 200

    with app.app_context():
        db.create_all()

    return app


app = create_app()


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "5000")))
