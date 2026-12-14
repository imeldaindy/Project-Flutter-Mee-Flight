<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title', 'Admin') · Mee-Flight</title>
    <style>
        :root { --navy: #0B2E5C; --blue: #1F6FE0; --orange: #F5821F; --line: #E6EBF2; --muted: #64748B; }
        * { box-sizing: border-box; }
        body { margin: 0; font-family: system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif; color: #0F172A; background: #F5F8FC; }
        header { background: var(--navy); color: #fff; padding: 0 24px; display: flex; align-items: center; gap: 24px; flex-wrap: wrap; }
        .brand { font-weight: 700; font-size: 18px; padding: 16px 0; }
        header nav { display: flex; gap: 4px; flex: 1; flex-wrap: wrap; }
        header nav a { color: #cfe0f7; text-decoration: none; padding: 18px 14px 15px; font-size: 14px; border-bottom: 3px solid transparent; }
        header nav a.active { color: #fff; border-bottom-color: var(--orange); }
        header form button { background: transparent; border: 1px solid #5d7fa8; color: #fff; padding: 7px 14px; border-radius: 8px; cursor: pointer; }
        main { max-width: 1100px; margin: 24px auto; padding: 0 20px 40px; }
        h1 { font-size: 22px; color: var(--navy); margin: 0 0 16px; }
        .flash { background: #E3F8EC; color: #136C3A; border: 1px solid #B7E6CB; padding: 10px 14px; border-radius: 10px; margin-bottom: 16px; }
        .cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 14px; }
        .card { background: #fff; border: 1px solid var(--line); border-radius: 14px; padding: 18px; text-decoration: none; color: inherit; display: block; }
        .card .num { display: block; font-size: 34px; font-weight: 700; color: var(--navy); }
        .card .label { color: var(--muted); font-size: 14px; }
        .panel { background: #fff; border: 1px solid var(--line); border-radius: 14px; padding: 18px; margin-bottom: 16px; }
        .table-wrap { overflow-x: auto; background: #fff; border: 1px solid var(--line); border-radius: 14px; }
        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        th, td { text-align: left; padding: 11px 14px; border-bottom: 1px solid var(--line); vertical-align: top; }
        th { background: #EEF4FB; color: var(--navy); font-weight: 600; white-space: nowrap; }
        tr:last-child td { border-bottom: 0; }
        .muted { color: var(--muted); font-size: 13px; }
        .badge { display: inline-block; padding: 3px 10px; border-radius: 999px; font-size: 12px; font-weight: 600; }
        .badge.wait { background: #FFEBDB; color: #B25300; }
        .badge.ok { background: #DDF6E8; color: #136C3A; }
        .btn { background: var(--blue); color: #fff; border: 0; padding: 8px 14px; border-radius: 8px; cursor: pointer; font-size: 13px; text-decoration: none; display: inline-block; }
        .btn.light { background: #E3EDFB; color: var(--blue); }
        .filters { display: flex; gap: 8px; margin-bottom: 14px; }
        .filters a { padding: 6px 14px; border-radius: 999px; border: 1px solid var(--line); background: #fff; color: var(--navy); text-decoration: none; font-size: 13px; }
        .filters a.active { background: var(--navy); color: #fff; border-color: var(--navy); }
        input[type=text], input[type=email], input[type=password] { width: 100%; padding: 9px 10px; border: 1px solid #CBD5E1; border-radius: 8px; font-size: 14px; }
        .row-form { display: flex; gap: 6px; align-items: center; }
        .row-form input { width: 90px; }
        .row-form input.wide { width: 150px; }
        .thumb { max-width: 240px; max-height: 200px; border-radius: 10px; border: 1px solid var(--line); display: block; }
        .file { display: inline-block; vertical-align: top; margin: 0 14px 14px 0; }
        .file-card { border: 1px solid var(--line); border-radius: 10px; padding: 14px; width: 240px; background: #F8FAFD; }
        .error { color: #C62828; font-size: 13px; margin-top: 6px; }
    </style>
</head>
<body>
@if (auth()->check() && auth()->user()->is_admin)
    <header>
        <div class="brand">Mee-Flight · Petugas</div>
        <nav>
            <a href="{{ route('admin.dashboard') }}" class="{{ request()->routeIs('admin.dashboard') ? 'active' : '' }}">Ringkasan</a>
            <a href="{{ route('admin.assistance') }}" class="{{ request()->routeIs('admin.assistance*') ? 'active' : '' }}">Bantuan</a>
            <a href="{{ route('admin.complaints') }}" class="{{ request()->routeIs('admin.complaints*') ? 'active' : '' }}">Keluhan</a>
            <a href="{{ route('admin.flights') }}" class="{{ request()->routeIs('admin.flights*') ? 'active' : '' }}">Penerbangan</a>
        </nav>
        <form method="POST" action="{{ route('admin.logout') }}">
            @csrf
            <button type="submit">Keluar</button>
        </form>
    </header>
@endif
<main>
    @if (session('ok'))
        <div class="flash">{{ session('ok') }}</div>
    @endif
    @yield('content')
</main>
</body>
</html>