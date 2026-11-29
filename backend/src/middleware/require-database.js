export function requireDatabase(databaseReady) {
  return (request, response, next) => {
    if (!databaseReady()) {
      response.status(503).json({
        error: { message: 'Database is unavailable. Please try again later.' },
      });
      return;
    }
    next();
  };
}
