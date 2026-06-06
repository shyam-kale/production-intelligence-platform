import React from 'react';
import { useQuery } from '@tanstack/react-query';
import { AlertTriangle, Activity, Bell, TrendingUp, ArrowUpRight, Clock, CheckCircle2, XCircle } from 'lucide-react';
import { AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, BarChart, Bar } from 'recharts';
import api from '../api/client';

interface Stats { activeIncidents: number; criticalIncidents: number; firingAlerts: number; totalToday?: number; }
interface Incident {
  incidentUuid: string; title: string; severity: string;
  status: string; detectedAt: string; affectedService: string; type: string;
}

const severityColor: Record<string, { bg: string; text: string; dot: string }> = {
  CRITICAL: { bg: 'rgba(239,68,68,0.15)',  text: '#f87171', dot: '#ef4444' },
  HIGH:     { bg: 'rgba(249,115,22,0.15)', text: '#fb923c', dot: '#f97316' },
  MEDIUM:   { bg: 'rgba(234,179,8,0.15)',  text: '#facc15', dot: '#eab308' },
  LOW:      { bg: 'rgba(34,197,94,0.15)',  text: '#4ade80', dot: '#22c55e' },
};

const statusIcon: Record<string, React.ReactNode> = {
  OPEN:         <XCircle size={14} className="text-red-400" />,
  ACKNOWLEDGED: <Clock size={14} className="text-yellow-400" />,
  RESOLVED:     <CheckCircle2 size={14} className="text-green-400" />,
};

// Mock chart data for visual richness
const areaData = Array.from({ length: 12 }, (_, i) => ({
  time: `${String(i * 2).padStart(2, '0')}:00`,
  errors: Math.floor(Math.random() * 40 + 5),
  latency: Math.floor(Math.random() * 300 + 100),
}));

const barData = [
  { name: 'Mon', incidents: 4 }, { name: 'Tue', incidents: 7 },
  { name: 'Wed', incidents: 3 }, { name: 'Thu', incidents: 9 },
  { name: 'Fri', incidents: 5 }, { name: 'Sat', incidents: 2 },
  { name: 'Sun', incidents: 6 },
];

const StatCard: React.FC<{
  title: string; value: number | string; subtitle: string;
  icon: React.ReactNode; gradient: string; trend?: string;
}> = ({ title, value, subtitle, icon, gradient, trend }) => (
  <div className="rounded-2xl p-5 relative overflow-hidden" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.5)' }}>
    <div className="absolute top-0 right-0 w-32 h-32 rounded-full opacity-10 -translate-y-8 translate-x-8" style={{ background: gradient }} />
    <div className="flex items-start justify-between mb-4">
      <div className="w-10 h-10 rounded-xl flex items-center justify-center" style={{ background: gradient + '33' }}>
        {icon}
      </div>
      {trend && (
        <span className="flex items-center gap-1 text-xs text-green-400 bg-green-400/10 px-2 py-1 rounded-lg">
          <ArrowUpRight size={12} /> {trend}
        </span>
      )}
    </div>
    <p className="text-3xl font-bold text-white mb-1">{value ?? '—'}</p>
    <p className="text-sm font-medium text-slate-300">{title}</p>
    <p className="text-xs text-slate-500 mt-0.5">{subtitle}</p>
  </div>
);

const CustomTooltip = ({ active, payload, label }: any) => {
  if (!active || !payload?.length) return null;
  return (
    <div className="rounded-xl px-3 py-2 text-xs" style={{ background: '#1e293b', border: '1px solid #334155' }}>
      <p className="text-slate-400 mb-1">{label}</p>
      {payload.map((p: any) => (
        <p key={p.name} style={{ color: p.color }}>{p.name}: <span className="text-white font-medium">{p.value}</span></p>
      ))}
    </div>
  );
};

const Dashboard: React.FC = () => {
  const { data: stats, isLoading: statsLoading } = useQuery<Stats>({
    queryKey: ['stats'],
    queryFn: () => api.get('/incidents/stats').then(r => r.data),
    refetchInterval: 30_000,
  });

  const { data: incidents, isLoading: incLoading } = useQuery<{ content: Incident[] }>({
    queryKey: ['incidents-recent'],
    queryFn: () => api.get('/incidents?size=5&sort=detectedAt,desc').then(r => r.data),
    refetchInterval: 30_000,
  });

  return (
    <div className="space-y-6">
      {/* Stat Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        <StatCard
          title="Active Incidents"
          value={statsLoading ? '...' : (stats?.activeIncidents ?? 0)}
          subtitle="Requires immediate attention"
          icon={<AlertTriangle size={18} className="text-orange-400" />}
          gradient="linear-gradient(135deg,#f97316,#ea580c)"
        />
        <StatCard
          title="Critical Severity"
          value={statsLoading ? '...' : (stats?.criticalIncidents ?? 0)}
          subtitle="Highest priority incidents"
          icon={<Activity size={18} className="text-red-400" />}
          gradient="linear-gradient(135deg,#ef4444,#dc2626)"
        />
        <StatCard
          title="Firing Alerts"
          value={statsLoading ? '...' : (stats?.firingAlerts ?? 0)}
          subtitle="Active threshold breaches"
          icon={<Bell size={18} className="text-yellow-400" />}
          gradient="linear-gradient(135deg,#eab308,#ca8a04)"
        />
        <StatCard
          title="System Health"
          value="98.2%"
          subtitle="Overall uptime this week"
          icon={<TrendingUp size={18} className="text-green-400" />}
          gradient="linear-gradient(135deg,#22c55e,#16a34a)"
          trend="+0.3%"
        />
      </div>

      {/* Charts Row */}
      <div className="grid grid-cols-1 xl:grid-cols-3 gap-4">
        {/* Area Chart */}
        <div className="xl:col-span-2 rounded-2xl p-5" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.5)' }}>
          <div className="flex items-center justify-between mb-5">
            <div>
              <h3 className="text-white font-semibold">Error Rate & Latency</h3>
              <p className="text-slate-500 text-xs mt-0.5">Last 24 hours</p>
            </div>
            <div className="flex items-center gap-4 text-xs text-slate-400">
              <span className="flex items-center gap-1.5"><span className="w-3 h-0.5 bg-blue-500 inline-block rounded" /> Errors</span>
              <span className="flex items-center gap-1.5"><span className="w-3 h-0.5 bg-purple-500 inline-block rounded" /> Latency</span>
            </div>
          </div>
          <ResponsiveContainer width="100%" height={200}>
            <AreaChart data={areaData} margin={{ top: 5, right: 5, bottom: 0, left: -20 }}>
              <defs>
                <linearGradient id="errGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#3b82f6" stopOpacity={0.3} />
                  <stop offset="95%" stopColor="#3b82f6" stopOpacity={0} />
                </linearGradient>
                <linearGradient id="latGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#a855f7" stopOpacity={0.3} />
                  <stop offset="95%" stopColor="#a855f7" stopOpacity={0} />
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="rgba(51,65,85,0.4)" />
              <XAxis dataKey="time" tick={{ fill: '#64748b', fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: '#64748b', fontSize: 11 }} axisLine={false} tickLine={false} />
              <Tooltip content={<CustomTooltip />} />
              <Area type="monotone" dataKey="errors" name="Errors" stroke="#3b82f6" strokeWidth={2} fill="url(#errGrad)" />
              <Area type="monotone" dataKey="latency" name="Latency(ms)" stroke="#a855f7" strokeWidth={2} fill="url(#latGrad)" />
            </AreaChart>
          </ResponsiveContainer>
        </div>

        {/* Bar Chart */}
        <div className="rounded-2xl p-5" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.5)' }}>
          <div className="mb-5">
            <h3 className="text-white font-semibold">Weekly Incidents</h3>
            <p className="text-slate-500 text-xs mt-0.5">This week</p>
          </div>
          <ResponsiveContainer width="100%" height={200}>
            <BarChart data={barData} margin={{ top: 5, right: 5, bottom: 0, left: -20 }}>
              <CartesianGrid strokeDasharray="3 3" stroke="rgba(51,65,85,0.4)" vertical={false} />
              <XAxis dataKey="name" tick={{ fill: '#64748b', fontSize: 11 }} axisLine={false} tickLine={false} />
              <YAxis tick={{ fill: '#64748b', fontSize: 11 }} axisLine={false} tickLine={false} />
              <Tooltip content={<CustomTooltip />} />
              <Bar dataKey="incidents" name="Incidents" fill="#3b82f6" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Recent Incidents Table */}
      <div className="rounded-2xl overflow-hidden" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.5)' }}>
        <div className="flex items-center justify-between px-5 py-4" style={{ borderBottom: '1px solid rgba(51,65,85,0.4)' }}>
          <div>
            <h3 className="text-white font-semibold">Recent Incidents</h3>
            <p className="text-slate-500 text-xs mt-0.5">Latest 5 incidents</p>
          </div>
          <a href="/incidents" className="text-xs text-blue-400 hover:text-blue-300 flex items-center gap-1 transition-colors">
            View all <ArrowUpRight size={12} />
          </a>
        </div>

        {incLoading ? (
          <div className="p-6 space-y-3">
            {[1,2,3].map(i => <div key={i} className="skeleton h-10 w-full" />)}
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr style={{ borderBottom: '1px solid rgba(51,65,85,0.3)' }}>
                  {['Incident', 'Service', 'Severity', 'Status', 'Detected'].map(h => (
                    <th key={h} className="text-left px-5 py-3 text-xs font-medium text-slate-500 uppercase tracking-wider">{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {incidents?.content.length ? incidents.content.map((inc, idx) => {
                  const sc = severityColor[inc.severity] ?? { bg: '#1e293b', text: '#94a3b8', dot: '#64748b' };
                  return (
                    <tr key={inc.incidentUuid} className="transition-colors hover:bg-slate-800/30" style={{ borderBottom: idx < (incidents.content.length - 1) ? '1px solid rgba(51,65,85,0.2)' : 'none' }}>
                      <td className="px-5 py-3.5">
                        <p className="text-white font-medium text-sm">{inc.title}</p>
                        <p className="text-slate-500 text-xs mt-0.5">{inc.type?.replace(/_/g, ' ')}</p>
                      </td>
                      <td className="px-5 py-3.5">
                        <span className="text-slate-300 text-xs font-mono bg-slate-800 px-2 py-1 rounded-lg">{inc.affectedService ?? '—'}</span>
                      </td>
                      <td className="px-5 py-3.5">
                        <span className="flex items-center gap-1.5 w-fit px-2.5 py-1 rounded-lg text-xs font-semibold" style={{ background: sc.bg, color: sc.text }}>
                          <span className="w-1.5 h-1.5 rounded-full flex-shrink-0" style={{ background: sc.dot }} />
                          {inc.severity}
                        </span>
                      </td>
                      <td className="px-5 py-3.5">
                        <span className="flex items-center gap-1.5 text-xs text-slate-300">
                          {statusIcon[inc.status]} {inc.status}
                        </span>
                      </td>
                      <td className="px-5 py-3.5 text-slate-400 text-xs">
                        {new Date(inc.detectedAt).toLocaleString()}
                      </td>
                    </tr>
                  );
                }) : (
                  <tr>
                    <td colSpan={5} className="py-12 text-center text-slate-500">
                      <Activity size={32} className="mx-auto mb-3 opacity-30" />
                      <p>No incidents detected</p>
                      <p className="text-xs mt-1 text-slate-600">System is running normally</p>
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
};

export default Dashboard;
