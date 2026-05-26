from flask import Flask, Response

app = Flask(__name__)

@app.get('/api/v1')
def hello():
    return Response('hello world\n', status=200, mimetype='text/plain')

@app.get('/healthcheck')
def healthcheck():
    return Response('healthy\n', status=200, mimetype='text/plain')

@app.errorhandler(404)
def not_found(_):
    return Response('not found\n', status=404, mimetype='text/plain')

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
