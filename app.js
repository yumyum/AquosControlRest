const express = require('express');
const logger = require('morgan');

const routes = require('./routes/index');
const { createAuthMiddleware } = require('./middleware/auth');

const app = express();

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));

app.use('/', createAuthMiddleware(process.env.API_TOKEN), routes);

// catch 404 and forward to error handler
app.use((req, res) => {
  res.status(404).send('Not Found');
});

// error handler
app.use((err, req, res, next) => {
  console.error(err);
  res.status(err.status || 500).send(err.message || 'Internal Server Error');
});

module.exports = app;
