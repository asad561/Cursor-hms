import { Route, Routes, Navigate } from 'react-router-dom'
import AppLayout from './layouts/AppLayout'
import Dashboard from './pages/Dashboard'
import Restaurants from './pages/Restaurants'
import Menu from './pages/Menu'
import HallsTables from './pages/HallsTables'
import Orders from './pages/Orders'
import Kitchen from './pages/Kitchen'
import Waiters from './pages/Waiters'
import Reports from './pages/Reports'
import Settings from './pages/Settings'
import Login from './pages/Login'
import { RequireAuth } from './components/RequireAuth'

function App() {
  return (
    <Routes>
      <Route path="/login" element={<Login />} />
      <Route
        element={
          <RequireAuth>
            <AppLayout />
          </RequireAuth>
        }
      >
        <Route index element={<Dashboard />} />
        <Route path="dashboard" element={<Dashboard />} />
        <Route path="restaurants" element={<Restaurants />} />
        <Route path="menu" element={<Menu />} />
        <Route path="halls-tables" element={<HallsTables />} />
        <Route path="orders" element={<Orders />} />
        <Route path="kitchen" element={<Kitchen />} />
        <Route path="waiters" element={<Waiters />} />
        <Route path="reports" element={<Reports />} />
        <Route path="settings" element={<Settings />} />
        <Route path="*" element={<Navigate to="/dashboard" replace />} />
      </Route>
    </Routes>
  )
}

export default App
