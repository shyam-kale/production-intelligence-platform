import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import { Activity, Eye, EyeOff, Loader2, Shield, Zap, BarChart3 } from 'lucide-react';

const Login: React.FC = () => {
  const [username, setUsername] = useState('admin');
  const [password, setPassword] = useState('');
  const [showPass, setShowPass] = useState(false);
  const [error, setError]       = useState('');
  const [loading, setLoading]   = useState(false);
  const { login } = useAuth();
  const navigate  = useNavigate();

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      await login(username, password);
      navigate('/');
    } catch {
      setError('Invalid username or password. Try admin / Admin@123');
    } finally {
      setLoading(false);
    }
  };

  const features = [
    { icon: Zap,       label: 'Real-time Incident Detection',  desc: 'Automated anomaly detection every 2 minutes' },
    { icon: Shield,    label: 'Deployment Safety Analysis',    desc: 'SAFE / RISKY / BLOCKED risk scoring' },
    { icon: BarChart3, label: 'Metrics & Log Intelligence',    desc: 'CloudWatch integration with correlation IDs' },
  ];

  return (
    <div className="min-h-screen flex" style={{ background: 'linear-gradient(135deg, #0a0f1e 0%, #0f172a 50%, #0a0f1e 100%)' }}>
      {/* Left panel */}
      <div className="hidden lg:flex flex-col justify-between w-1/2 p-12" style={{ background: 'linear-gradient(135deg, #0f172a, #1e1b4b)' }}>
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-blue-600 flex items-center justify-center">
            <Activity size={20} className="text-white" />
          </div>
          <div>
            <p className="text-white font-bold text-lg leading-none">Production Intelligence</p>
            <p className="text-blue-400 text-xs">Platform v1.0</p>
          </div>
        </div>

        <div>
          <h1 className="text-4xl font-bold text-white leading-tight mb-4">
            Monitor. Detect.<br />
            <span className="text-blue-400">Respond.</span>
          </h1>
          <p className="text-slate-400 text-lg mb-12">
            Production-grade intelligence platform for real-time incident detection and deployment safety analysis.
          </p>

          <div className="space-y-6">
            {features.map(({ icon: Icon, label, desc }) => (
              <div key={label} className="flex items-start gap-4">
                <div className="w-10 h-10 rounded-lg bg-blue-600/20 border border-blue-500/30 flex items-center justify-center flex-shrink-0">
                  <Icon size={18} className="text-blue-400" />
                </div>
                <div>
                  <p className="text-white font-medium text-sm">{label}</p>
                  <p className="text-slate-500 text-xs mt-0.5">{desc}</p>
                </div>
              </div>
            ))}
          </div>
        </div>

        <div className="flex items-center gap-2">
          <div className="w-2 h-2 rounded-full bg-green-400 relative">
            <span className="absolute inset-0 rounded-full bg-green-400 animate-ping opacity-75" />
          </div>
          <p className="text-slate-500 text-xs">All systems operational</p>
        </div>
      </div>

      {/* Right panel */}
      <div className="flex-1 flex items-center justify-center p-8">
        <div className="w-full max-w-md">
          {/* Mobile logo */}
          <div className="flex items-center gap-3 mb-8 lg:hidden">
            <div className="w-10 h-10 rounded-xl bg-blue-600 flex items-center justify-center">
              <Activity size={20} className="text-white" />
            </div>
            <p className="text-white font-bold text-lg">Production Intelligence</p>
          </div>

          <div className="mb-8">
            <h2 className="text-3xl font-bold text-white">Welcome back</h2>
            <p className="text-slate-400 mt-2">Sign in to access your dashboard</p>
          </div>

          <form onSubmit={handleSubmit} className="space-y-5">
            {error && (
              <div className="flex items-start gap-3 bg-red-950/50 border border-red-800/50 text-red-300 text-sm px-4 py-3 rounded-xl">
                <span className="text-red-400 mt-0.5">⚠</span>
                <span>{error}</span>
              </div>
            )}

            <div>
              <label className="block text-sm font-medium text-slate-300 mb-2">Username</label>
              <input
                type="text"
                value={username}
                onChange={e => setUsername(e.target.value)}
                required
                className="w-full rounded-xl px-4 py-3 text-white text-sm outline-none transition-all"
                style={{ background: '#1e293b', border: '1px solid #334155' }}
                onFocus={e => e.target.style.borderColor = '#3b82f6'}
                onBlur={e => e.target.style.borderColor = '#334155'}
                placeholder="Enter username"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-slate-300 mb-2">Password</label>
              <div className="relative">
                <input
                  type={showPass ? 'text' : 'password'}
                  value={password}
                  onChange={e => setPassword(e.target.value)}
                  required
                  className="w-full rounded-xl px-4 py-3 pr-12 text-white text-sm outline-none transition-all"
                  style={{ background: '#1e293b', border: '1px solid #334155' }}
                  onFocus={e => e.target.style.borderColor = '#3b82f6'}
                  onBlur={e => e.target.style.borderColor = '#334155'}
                  placeholder="Enter password"
                />
                <button
                  type="button"
                  onClick={() => setShowPass(!showPass)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-white transition-colors"
                >
                  {showPass ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="w-full flex items-center justify-center gap-2 py-3 rounded-xl font-semibold text-white transition-all text-sm"
              style={{ background: loading ? '#1d4ed8' : 'linear-gradient(135deg, #2563eb, #1d4ed8)', opacity: loading ? 0.8 : 1 }}
            >
              {loading ? <Loader2 size={16} className="animate-spin" /> : null}
              {loading ? 'Signing in...' : 'Sign In'}
            </button>
          </form>

          <div className="mt-6 p-4 rounded-xl" style={{ background: '#1e293b', border: '1px solid #334155' }}>
            <p className="text-xs text-slate-400 font-medium mb-1">Default credentials</p>
            <p className="text-xs text-slate-300">Username: <span className="text-blue-400 font-mono">admin</span></p>
            <p className="text-xs text-slate-300">Password: <span className="text-blue-400 font-mono">Admin@123</span></p>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Login;
