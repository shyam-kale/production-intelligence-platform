import React, { useState } from 'react';
import { useMutation } from '@tanstack/react-query';
import { Shield, ShieldAlert, ShieldX, Loader2, Cpu, MemoryStick, Wifi, Gauge, ChevronRight, CheckCircle2, XCircle, AlertTriangle } from 'lucide-react';
import { RadialBarChart, RadialBar, ResponsiveContainer, Tooltip } from 'recharts';
import api from '../api/client';

interface SafetyResult {
  service: string; decision: 'SAFE' | 'RISKY' | 'BLOCKED';
  reason: string; riskScore: number;
  cpu: number; memory: number; errorRate: number; latencyMs: number;
  analyzedAt: string; metricsAvailable: boolean;
}

const SERVICES = [
  'api-gateway', 'auth-service', 'data-processor',
  'notification-service', 'payment-service', 'user-service',
];

const decisionConfig = {
  SAFE: {
    icon: Shield,
    label: 'Safe to Deploy',
    sublabel: 'All metrics within acceptable thresholds',
    gradient: 'linear-gradient(135deg, #22c55e, #16a34a)',
    bg: 'rgba(34,197,94,0.08)',
    border: 'rgba(34,197,94,0.25)',
    text: '#4ade80',
    checks: ['Error rate normal', 'CPU utilization OK', 'Memory within limits', 'Latency acceptable'],
  },
  RISKY: {
    icon: ShieldAlert,
    label: 'Risky — Proceed with Caution',
    sublabel: 'Some metrics are elevated. Monitor closely.',
    gradient: 'linear-gradient(135deg, #eab308, #ca8a04)',
    bg: 'rgba(234,179,8,0.08)',
    border: 'rgba(234,179,8,0.25)',
    text: '#facc15',
    checks: ['Elevated metrics detected', 'Rollback plan required', 'Monitor after deploy', 'Notify on-call team'],
  },
  BLOCKED: {
    icon: ShieldX,
    label: 'Blocked — Do Not Deploy',
    sublabel: 'Critical thresholds exceeded. Deployment blocked.',
    gradient: 'linear-gradient(135deg, #ef4444, #dc2626)',
    bg: 'rgba(239,68,68,0.08)',
    border: 'rgba(239,68,68,0.25)',
    text: '#f87171',
    checks: ['Critical metrics exceeded', 'Deployment blocked', 'Investigate root cause', 'Escalate to team lead'],
  },
};

const MetricCard: React.FC<{
  icon: React.ReactNode; label: string; value: string;
  percent: number; color: string; bg: string;
}> = ({ icon, label, value, percent, color, bg }) => {
  const barColor = percent > 85 ? '#ef4444' : percent > 60 ? '#eab308' : '#22c55e';
  return (
    <div className="rounded-xl p-4" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.5)' }}>
      <div className="flex items-center justify-between mb-3">
        <div className="flex items-center gap-2">
          <div className="w-8 h-8 rounded-lg flex items-center justify-center" style={{ background: bg }}>
            {icon}
          </div>
          <span className="text-slate-400 text-xs font-medium">{label}</span>
        </div>
        <span className="text-white font-bold text-sm">{value}</span>
      </div>
      <div className="h-1.5 rounded-full overflow-hidden" style={{ background: '#1e293b' }}>
        <div
          className="h-full rounded-full transition-all duration-700"
          style={{ width: `${Math.min(percent, 100)}%`, background: barColor }}
        />
      </div>
      <div className="flex justify-between mt-1.5">
        <span className="text-xs text-slate-600">0</span>
        <span className="text-xs" style={{ color: barColor }}>{percent.toFixed(0)}%</span>
      </div>
    </div>
  );
};

const RiskGauge: React.FC<{ score: number; color: string }> = ({ score, color }) => {
  const data = [{ value: score, fill: color }, { value: 100 - score, fill: 'rgba(51,65,85,0.3)' }];
  return (
    <div className="relative w-32 h-32">
      <ResponsiveContainer width="100%" height="100%">
        <RadialBarChart cx="50%" cy="50%" innerRadius="60%" outerRadius="90%" data={data} startAngle={90} endAngle={-270}>
          <RadialBar dataKey="value" cornerRadius={4} />
        </RadialBarChart>
      </ResponsiveContainer>
      <div className="absolute inset-0 flex flex-col items-center justify-center">
        <span className="text-2xl font-bold text-white">{score}</span>
        <span className="text-xs text-slate-500">/ 100</span>
      </div>
    </div>
  );
};

const Deployment: React.FC = () => {
  const [selectedService, setSelectedService] = useState(SERVICES[0]);
  const [result, setResult] = useState<SafetyResult | null>(null);

  const { mutate: analyze, isPending } = useMutation({
    mutationFn: (service: string) =>
      api.get<SafetyResult>(`/deployment/safety/${service}`).then(r => r.data),
    onSuccess: setResult,
  });

  const cfg = result ? decisionConfig[result.decision] : null;
  const DecisionIcon = cfg?.icon;

  return (
    <div className="max-w-4xl space-y-5">
      {/* Service Selector */}
      <div className="rounded-2xl p-5" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.5)' }}>
        <h3 className="text-white font-semibold mb-1">Analyze Deployment Safety</h3>
        <p className="text-slate-500 text-xs mb-4">Select a service to check if it's safe to deploy based on current metrics</p>

        <div className="flex gap-3">
          <div className="relative flex-1">
            <select
              value={selectedService}
              onChange={e => setSelectedService(e.target.value)}
              className="w-full rounded-xl px-4 py-3 text-white text-sm outline-none appearance-none"
              style={{ background: '#1e293b', border: '1px solid #334155' }}
            >
              {SERVICES.map(s => <option key={s} value={s}>{s}</option>)}
            </select>
            <ChevronRight size={14} className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-500 rotate-90 pointer-events-none" />
          </div>
          <button
            onClick={() => analyze(selectedService)}
            disabled={isPending}
            className="flex items-center gap-2 px-6 py-3 rounded-xl font-semibold text-white text-sm transition-all hover:opacity-90 disabled:opacity-60"
            style={{ background: 'linear-gradient(135deg, #2563eb, #1d4ed8)' }}
          >
            {isPending ? <Loader2 size={15} className="animate-spin" /> : <Shield size={15} />}
            {isPending ? 'Analyzing...' : 'Analyze'}
          </button>
        </div>

        {/* Service grid */}
        <div className="grid grid-cols-3 sm:grid-cols-6 gap-2 mt-4">
          {SERVICES.map(s => (
            <button
              key={s}
              onClick={() => setSelectedService(s)}
              className="px-3 py-2 rounded-xl text-xs transition-all"
              style={{
                background: selectedService === s ? 'rgba(59,130,246,0.2)' : '#1e293b',
                border: `1px solid ${selectedService === s ? 'rgba(59,130,246,0.5)' : '#334155'}`,
                color: selectedService === s ? '#60a5fa' : '#94a3b8',
              }}
            >
              {s.split('-')[0]}
            </button>
          ))}
        </div>
      </div>

      {/* Result */}
      {result && cfg && DecisionIcon && (
        <>
          {/* Decision Banner */}
          <div className="rounded-2xl p-5" style={{ background: cfg.bg, border: `1px solid ${cfg.border}` }}>
            <div className="flex items-start gap-4">
              <div className="w-14 h-14 rounded-2xl flex items-center justify-center flex-shrink-0" style={{ background: cfg.gradient }}>
                <DecisionIcon size={26} className="text-white" />
              </div>
              <div className="flex-1">
                <div className="flex items-center gap-3 flex-wrap">
                  <h3 className="text-xl font-bold" style={{ color: cfg.text }}>{cfg.label}</h3>
                  <span className="text-xs px-2.5 py-1 rounded-lg font-semibold" style={{ background: cfg.bg, color: cfg.text, border: `1px solid ${cfg.border}` }}>
                    {result.service}
                  </span>
                </div>
                <p className="text-slate-400 text-sm mt-1">{cfg.sublabel}</p>
                <p className="text-slate-300 text-sm mt-3 leading-relaxed">{result.reason}</p>
              </div>
              <RiskGauge score={result.riskScore} color={cfg.text} />
            </div>

            {/* Checklist */}
            <div className="grid grid-cols-2 sm:grid-cols-4 gap-2 mt-4">
              {cfg.checks.map((check, i) => (
                <div key={i} className="flex items-center gap-2 text-xs" style={{ color: cfg.text }}>
                  {result.decision === 'BLOCKED'
                    ? <XCircle size={12} />
                    : result.decision === 'RISKY'
                    ? <AlertTriangle size={12} />
                    : <CheckCircle2 size={12} />}
                  <span className="text-slate-300">{check}</span>
                </div>
              ))}
            </div>
          </div>

          {/* Metrics Grid */}
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-4">
            <MetricCard
              icon={<Cpu size={15} className="text-blue-400" />}
              label="CPU Usage"
              value={`${result.cpu.toFixed(1)}%`}
              percent={result.cpu}
              color="#3b82f6"
              bg="rgba(59,130,246,0.15)"
            />
            <MetricCard
              icon={<MemoryStick size={15} className="text-purple-400" />}
              label="Memory"
              value={`${result.memory.toFixed(1)}%`}
              percent={result.memory}
              color="#a855f7"
              bg="rgba(168,85,247,0.15)"
            />
            <MetricCard
              icon={<Wifi size={15} className="text-orange-400" />}
              label="Error Rate"
              value={`${result.errorRate.toFixed(2)}%`}
              percent={(result.errorRate / 10) * 100}
              color="#f97316"
              bg="rgba(249,115,22,0.15)"
            />
            <MetricCard
              icon={<Gauge size={15} className="text-cyan-400" />}
              label="P99 Latency"
              value={`${result.latencyMs}ms`}
              percent={(result.latencyMs / 5000) * 100}
              color="#06b6d4"
              bg="rgba(6,182,212,0.15)"
            />
          </div>

          <p className="text-slate-600 text-xs text-right">
            Analyzed at {new Date(result.analyzedAt).toLocaleString()}
            {!result.metricsAvailable && ' · Using simulated metrics (AWS not configured)'}
          </p>
        </>
      )}

      {/* Empty state */}
      {!result && !isPending && (
        <div className="rounded-2xl p-12 text-center" style={{ background: '#0f172a', border: '1px solid rgba(51,65,85,0.3)', borderStyle: 'dashed' }}>
          <Shield size={40} className="mx-auto mb-4 text-slate-700" />
          <p className="text-slate-400 font-medium">Select a service and click Analyze</p>
          <p className="text-slate-600 text-sm mt-1">Get a real-time deployment safety assessment</p>
        </div>
      )}
    </div>
  );
};

export default Deployment;
