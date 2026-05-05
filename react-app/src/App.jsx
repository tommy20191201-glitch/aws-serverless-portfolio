import React, { useState, useEffect } from 'react';
import './App.css';

const API_URL = 'https://5vp7442wti.execute-api.ap-northeast-1.amazonaws.com/prod/todos';

function App() {
  const [todos, setTodos] = useState([]);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  useEffect(() => {
    fetchTodos();
  }, []);

  const fetchTodos = async () => {
    setLoading(true);
    setError(null);
    try {
      const response = await fetch(API_URL);
      const data = await response.json();
      setTodos(data.data || []);
    } catch (err) {
      console.error('Error fetching todos:', err);
      setError('Failed to fetch todos');
    } finally {
      setLoading(false);
    }
  };

  const addTodo = async () => {
    if (!input.trim()) return;

    setError(null);
    try {
      const response = await fetch(API_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ title: input.trim() })
      });

      const data = await response.json();
      if (data.success) {
        setTodos([...todos, data.data]);
        setInput('');
      }
    } catch (err) {
      console.error('Error adding todo:', err);
      setError('Failed to add todo');
    }
  };

  const toggleTodo = async (id, completed) => {
    setError(null);
    try {
      const response = await fetch(`${API_URL}/${id}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ completed: !completed })
      });

      const data = await response.json();
      if (data.success) {
        setTodos(todos.map(t => t.id === id ? data.data : t));
      }
    } catch (err) {
      console.error('Error updating todo:', err);
      setError('Failed to update todo');
    }
  };

  const deleteTodo = async (id) => {
    setError(null);
    try {
      await fetch(`${API_URL}/${id}`, { method: 'DELETE' });
      setTodos(todos.filter(t => t.id !== id));
    } catch (err) {
      console.error('Error deleting todo:', err);
      setError('Failed to delete todo');
    }
  };

  return (
    <div className="App">
      <div className="container">
        <header className="header">
          <h1>📝 Serverless Todo App</h1>
          <p className="subtitle">AWS Lambda + DynamoDB + API Gateway</p>
        </header>

        {error && <div className="error-banner">{error}</div>}

        <div className="input-section">
          <input
            type="text"
            value={input}
            onChange={(e) => setInput(e.target.value)}
            onKeyPress={(e) => e.key === 'Enter' && addTodo()}
            placeholder="Add a new todo..."
            className="input-field"
          />
          <button onClick={addTodo} className="add-button">Add</button>
        </div>

        {loading && <p className="loading">Loading...</p>}

        {!loading && todos.length === 0 && (
          <p className="empty-state">No todos yet. Create one to get started!</p>
        )}

        {!loading && todos.length > 0 && (
          <div className="stats">
            <span>{todos.length} total</span>
            <span>{todos.filter(t => !t.completed).length} remaining</span>
          </div>
        )}

        <ul className="todo-list">
          {todos.map((todo) => (
            <li key={todo.id} className={`todo-item ${todo.completed ? 'completed' : ''}`}>
              <input
                type="checkbox"
                checked={todo.completed || false}
                onChange={() => toggleTodo(todo.id, todo.completed)}
                className="todo-checkbox"
              />
              <span className="todo-title">{todo.title}</span>
              <button
                onClick={() => deleteTodo(todo.id)}
                className="delete-button"
                aria-label="Delete todo"
              >×</button>
            </li>
          ))}
        </ul>
      </div>
    </div>
  );
}

export default App;
