
from flask import Flask

from app.config import Config
from app.db import init_db
from app.routes import bp


def create_app():
    app = Flask(__name__)

    app.config.from_object(Config)

    app.register_blueprint(bp)

    init_db(app)

    return app
