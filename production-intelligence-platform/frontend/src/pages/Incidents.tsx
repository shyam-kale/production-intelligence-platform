import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { CheckCircle2, Eye, RefreshCw, AlertTriangle, Clock, XCircle, Filter, Search } from 'lucide-react';
import api from '../api/client';

interface Incident {
  incidentUuid: string; title: string; description: string;
  severity: string; status: string; type: string;
  affectedService: string; errorRate: number; latencyMs: number; detectedAt: string;
}

const severityConfig: Record<string, { bg: string; text: string; border: string; dot: string }> = {
  CRITICAL: { bg: 'rgba(239,68,68,0.12)',  text: '#f87171', border: 'rgba(239,68,68,0.3)',  dot: '#ef4444' },
  HIGH:     { bg: 'rgba(249,115,22,0.12)', text: '#fb923c', border: 'rgba(249,115,22,0.3)', dot: '#f97316' },
  MEDIUM:   { bg: 'rgba(234,179,8,0.12)',  text: '#facc15', border: 'rgba(234,179,8,0.3)',  dot: '#eab308' },
  LOW:      { bg: 'rgba(34,197,94,0.12)',  text: '#4ade80', border: 'rgba(34,197,94,0.3)',  dot: '#22c55e' },
};

const statusConfig: Record<string, { icon: React.ReactNode; text: string; color: string }> = {
  OPEN:         { icon: <XCircle size={13} />,      text: 'Open',         color: '#f87171' },
  ACKNOWLEDGED: { icon: <Clock size={13} />,         text: 'Acknowledged', color: '#facc15' },
  RESOLVED:     { icon: <CheckCircle2 size={13} />,  text: 'Resolved',     color: '#4ade80' },
  CLOSED:       { icon: <CheckCircle2 size={13} />,  text: 'Closed',       color: '#64748b' },
};

const Incidents: React.FC = () => {
  const [statusFilter, setStatusFilter]     = useState('');
  const [severityFilter, setSeverityFilter] = useState('');
  const [search, setSearch]                 = useState('');
  const queryClient = useQueryClient();

  const { data, isLoading, refetch, isFetching } = useQuery<{ content: Incident[]; totalElements: number }>({
    queryKey: ['incidents', statusFilter, severityFilter],
    queryFn: () => {
      const params = new URLSearchParams({ size: '20', sort: 'detectedAt,desc' });
      if (statusFilter)   params.set('status', statusFilter);
      if (severityFilter) params.set('severity', severityFilter);
      return api.get(`/incidents?${params}`).then(r => r.data);
    },
    refetchInterval: 30_000,
  });

  const ackMutation = useMutation({
    mutationFn: (uuid: string) => api.post(`/incidents/${uuid}/acknowledge`),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['incidents'] }),
  });

  const resolveMutation = useMutation({
    mutationFn: (uuid: string) => api.post(`/incidents/${uuid}/resolve`, { notes: 'Resolved via dashboard' }),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['incidents'] }),
  });

  const filtered = data?.content.filter(inc =>
    !search || inc.title.toLowerCase().includes(search.toLowerCase()) ||
    (inc.affectedService ?? '').toLowerCase().includes(search.toLowerCase())
  ) ?? [];

  const counts = {
    OPEN:         data?.content.filter(i => i.status === 'OPEN').length ?? 0,
    ACKNOWLEDGED: data?.content.filter(i => i.status === 'ACKNOWLEDGED').length ?? 0,
    RESOLVED:     data?.content.filter(i => i.status === 'RESOLVED').length ?? 0,
  };

  return (
    <div className="space-y-5">
      {/* Summary Cards */}
      <div className="grid grid-cols-3 gap-4">
        {[
          { label: 'Open',         count: counts.OPEN,         color: '#ef4444', bg: 'rgba(239,68,68,0.1)',  icon: <XCircle size={16} className="text-red-400" /> },
          { label: 'Acknowledged', count: counts.ACKNOWLEDGED, color: '#eab308', bg: 'rgba(234,179,8,0.1)',  icon: <Clock size={16} className="text-yellow-400" /> },
          { label: 'Resolved',     count: counts.RESOLVED,     color: '#22c55e', bg: 'rgba(34,197,94,0.1)', icon: <CheckCircle2 size={16} className="text-green-400" /> },
        ].map(({ label, count, color, bg, icon }) => (
          <div key={label} className="rounded-2xl p-4 flex items-center gap-4" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.5)' }}>
            <div className="w-10 h-10 rounded-xl flex items-center justify-center" style={{ background: bg }}>
              {icon}
            </div>
            <div>
              <p className="text-2xl font-bold" style={{ color }}>{count}</p>
              <p className="text-slate-400 text-xs">{label}</p>
            </div>
          </div>
        ))}
      </div>

      {/* Filters & Search */}
      <div className="rounded-2xl p-4" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.5)' }}>
        <div className="flex flex-wrap items-center gap-3">
          {/* Search */}
          <div className="relative flex-1 min-w-48">
            <Search size={14} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-500" />
            <input
              type="text"
              value={search}
              onChange={e => setSearch(e.target.value)}
              placeholder="Search incidents..."
              className="w-full pl-9 pr-4 py-2 rounded-xl text-sm text-white outline-none"
              style={{ background: '#1e293b', border: '1px solid #334155' }}
            />
          </div>

          <div className="flex items-center gap-2">
            <Filter size={14} className="text-slate-500" />
            <select
              value={statusFilter}
              onChange={e => setStatusFilter(e.target.value)}
              className="rounded-xl px-3 py-2 text-sm text-white outline-none"
              style={{ background: '#1e293b', border: '1px solid #334155' }}
            >
              <option value="">All Statuses</option>
              <option value="OPEN">Open</option>
              <option value="ACKNOWLEDGED">Acknowledged</option>
              <option value="RESOLVED">Resolved</option>
            </select>
            <select
              value={severityFilter}
              onChange={e => setSeverityFilter(e.target.value)}
              className="rounded-xl px-3 py-2 text-sm text-white outline-none"
              style={{ background: '#1e293b', border: '1px solid #334155' }}
            >
              <option value="">All Severities</option>
              <option value="CRITICAL">Critical</option>
              <option value="HIGH">High</option>
              <option value="MEDIUM">Medium</option>
              <option value="LOW">Low</option>
            </select>
          </div>

          <button
            onClick={() => refetch()}
            disabled={isFetching}
            className="flex items-center gap-2 px-4 py-2 rounded-xl text-sm text-slate-300 hover:text-white transition-all"
            style={{ background: '#1e293b', border: '1px solid #334155' }}
          >
            <RefreshCw size={14} className={isFetching ? 'animate-spin' : ''} />
            Refresh
          </button>
        </div>
      </div>

      {/* Table */}
      <div className="rounded-2xl overflow-hidden" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.5)' }}>
        <div className="px-5 py-4 flex items-center justify-between" style={{ borderBottom: '1px solid rgba(51,65,85,0.4)' }}>
          <h3 className="text-white font-semibold">All Incidents</h3>
          <span className="text-xs text-slate-500 bg-slate-800 px-2.5 py-1 rounded-lg">
            {filtered.length} of {data?.totalElements ?? 0}
          </span>
        </div>

        {isLoading ? (
          <div className="p-6 space-y-3">
            {[1,2,3,4,5].map(i => <div key={i} className="skeleton h-14 w-full" />)}
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-sm">
              <thead>
                <tr style={{ borderBottom: '1px solid rgba(51,65,85,0.3)' }}>
                  {['Incident', 'Service', 'Severity', 'Status', 'Error Rate', 'Latency', 'Detected', 'Actions'].map(h => (
                    <th key={h} className="text-left px-5 py-3 text-xs font-medium text-slate-500 uppercase tracking-wider whitespace-nowrap">{h}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {filtered.length ? filtered.map((inc, idx) => {
                  const sc = severityConfig[inc.severity] ?? { bg: '#1e293b', text: '#94a3b8', border: '#334155', dot: '#64748b' };
                  const st = statusConfig[inc.status] ?? { icon: null, text: inc.status, color: '#94a3b8' };
                  return (
                    <tr
                      key={inc.incidentUuid}
                      className="transition-colors hover:bg-slate-800/20"
                      style={{ borderBottom: idx < filtered.length - 1 ? '1px solid rgba(51,65,85,0.2)' : 'none' }}
                    >
                      <td className="px-5 py-4 max-w-xs">
                        <p className="text-white font-medium text-sm truncate">{inc.title}</p>
                        <p className="text-slate-500 text-xs mt-0.5">{inc.type?.replace(/_/g, ' ')}</p>
                      </td>
                      <td className="px-5 py-4">
                        <span className="text-slate-300 text-xs font-mono bg-slate-800/80 px-2 py-1 rounded-lg whitespace-nowrap">
                          {inc.affectedService ?? '—'}
                        </span>
                      </td>
                      <td className="px-5 py-4">
                        <span className="flex items-center gap-1.5 w-fit px-2.5 py-1 rounded-lg text-xs font-semibold whitespace-nowrap"
                          style={{ background: sc.bg, color: sc.text, border: `1px solid ${sc.border}` }}>
                          <span className="w-1.5 h-1.5 rounded-full" style={{ background: sc.dot }} />
                          {inc.severity}
                        </span>
                      </td>
                      <td className="px-5 py-4">
                        <span className="flex items-center gap-1.5 text-xs whitespace-nowrap" style={{ color: st.color }}>
                          {st.icon} {st.text}
                        </span>
                      </td>
                      <td className="px-5 py-4 text-slate-300 text-xs">
                        {inc.errorRate != null ? `${inc.errorRate.toFixed(1)}%` : '—'}
                      </td>
                      <td className="px-5 py-4 text-slate-300 text-xs">
                        {inc.latencyMs != null ? `${inc.latencyMs}ms` : '—'}
                      </td>
                      <td className="px-5 py-4 text-slate-400 text-xs whitespace-nowrap">
                        {new Date(inc.detectedAt).toLocaleString()}
                      </td>
                      <td className="px-5 py-4">
                        <div className="flex items-center gap-2">
                          {inc.status === 'OPEN' && (
                            <button
                              onClick={() => ackMutation.mutate(inc.incidentUuid)}
                              disabled={ackMutation.isPending}
                              title="Acknowledge"
                              className="w-7 h-7 rounded-lg flex items-center justify-center transition-all hover:scale-110"
                              style={{ background: 'rgba(234,179,8,0.15)', border: '1px solid rgba(234,179,8,0.3)', color: '#facc15' }}
                            >
                              <Eye size={13} />
                            </button>
                          )}
                          {(inc.status === 'OPEN' || inc.status === 'ACKNOWLEDGED') && (
                            <button
                              onClick={() => resolveMutation.mutate(inc.incidentUuid)}
                              disabled={resolveMutation.isPending}
                              title="Resolve"
                              className="w-7 h-7 rounded-lg flex items-center justify-center transition-all hover:scale-110"
                              style={{ background: 'rgba(34,197,94,0.15)', border: '1px solid rgba(34,197,94,0.3)', color: '#4ade80' }}
                            >
                              <CheckCircle2 size={13} />
                            </button>
                          )}
                        </div>
                      </td>
                    </tr>
                  );
                }) : (
                  <tr>
                    <td colSpan={8} className="py-16 text-center">
                      <AlertTriangle size={36} className="mx-auto mb-3 text-slate-700" />
                      <p className="text-slate-500 font-medium">No incidents found</p>
                      <p className="text-slate-600 text-xs mt-1">Try adjusting your filters</p>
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

export default Incidents;
