export default function Dashboard() {
  return (
    <div className="space-y-4">
      <h1 className="text-2xl font-bold">Dashboard</h1>
      <div className="grid gap-3 grid-cols-1 md:grid-cols-3">
        <div className="p-4 border rounded-lg dark:border-gray-800">Total Revenue</div>
        <div className="p-4 border rounded-lg dark:border-gray-800">Active Restaurants</div>
        <div className="p-4 border rounded-lg dark:border-gray-800">Daily Sales</div>
      </div>
    </div>
  )
}
