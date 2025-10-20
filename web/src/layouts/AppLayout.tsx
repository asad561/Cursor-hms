import { NavLink, Outlet } from 'react-router-dom'
import { useEffect, useState } from 'react'

function DarkModeToggle() {
  const [dark, setDark] = useState<boolean>(() => {
    return (
      typeof window !== 'undefined' &&
      window.localStorage.getItem('theme') === 'dark'
    )
  })

  useEffect(() => {
    const root = document.documentElement
    if (dark) {
      root.classList.add('dark')
      window.localStorage.setItem('theme', 'dark')
    } else {
      root.classList.remove('dark')
      window.localStorage.setItem('theme', 'light')
    }
  }, [dark])

  return (
    <button
      className="px-3 py-1 rounded border text-sm hover:bg-gray-100 dark:hover:bg-gray-800"
      onClick={() => setDark((v) => !v)}
      aria-label="Toggle dark mode"
    >
      {dark ? 'Light' : 'Dark'}
    </button>
  )
}

function SidebarLink({ to, label }: { to: string; label: string }) {
  return (
    <NavLink
      to={to}
      className={({ isActive }) =>
        `block px-3 py-2 rounded hover:bg-gray-100 dark:hover:bg-gray-800 ${
          isActive ? 'bg-gray-100 dark:bg-gray-800 font-semibold' : ''
        }`
      }
    >
      {label}
    </NavLink>
  )
}

export default function AppLayout() {
  return (
    <div className="min-h-screen grid grid-cols-[16rem_1fr] grid-rows-[3.5rem_1fr]">
      <header className="col-span-2 flex items-center justify-between border-b px-4 dark:border-gray-800">
        <div className="flex items-center gap-2">
          <span className="font-bold">R&H</span>
          <span className="text-sm text-gray-500">Multi-tenant SaaS</span>
        </div>
        <div className="flex items-center gap-2">
          <DarkModeToggle />
        </div>
      </header>

      <aside className="border-r p-3 space-y-1 dark:border-gray-800">
        <SidebarLink to="/dashboard" label="Dashboard" />
        <SidebarLink to="/restaurants" label="Restaurants" />
        <SidebarLink to="/menu" label="Menu" />
        <SidebarLink to="/halls-tables" label="Halls & Tables" />
        <SidebarLink to="/orders" label="Orders" />
        <SidebarLink to="/kitchen" label="Kitchen" />
        <SidebarLink to="/waiters" label="Waiters" />
        <SidebarLink to="/reports" label="Reports" />
        <SidebarLink to="/settings" label="Settings" />
      </aside>

      <main className="p-4">
        <Outlet />
      </main>
    </div>
  )
}
