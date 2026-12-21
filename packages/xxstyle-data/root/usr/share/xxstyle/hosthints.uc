'use strict';
import * as fs from 'fs';
import { canon_ip } from './iputil.uc';

const DHCP_LEASES_PATH = '/tmp/dhcp.leases';

function run_command(cmd) {
	let p = fs.popen(cmd, 'r');
	if (p == null)
		return '';
	let out = '';
	while (true) {
		let chunk = p.read(65536);
		if (chunk == null) {
			if (fs.error() == 'Interrupted system call')
				continue;
			break;
		}
		if (!length(chunk))
			break;
		out += chunk;
		if (length(out) > 2097152)
			break;
	}
	p.close();
	return out;
}

function valid_mac(raw) {
	if (type(raw) != 'string')
		return null;
	let m = lc(trim(raw));
	return match(m, /^([0-9a-f]{2}:){5}[0-9a-f]{2}$/) ? m : null;
}

function is_ipv4(addr) {
	return type(addr) == 'string' && match(addr, /^\d+\.\d+\.\d+\.\d+$/) != null;
}

function is_ipv6(addr) {
	return type(addr) == 'string' && index(addr, ':') >= 0;
}

function clean_addr(raw) {
	if (type(raw) != 'string')
		return '';
	let s = trim(raw);
	if (!length(s))
		return '';
	let pct = index(s, '%');
	if (pct >= 0)
		s = substr(s, 0, pct);
	let slash = index(s, '/');
	if (slash >= 0)
		s = substr(s, 0, slash);
	return s;
}

function ip_key(addr) {
	return is_ipv4(addr) ? addr : canon_ip(addr);
}

function parse_dhcp_leases(raw) {
	let leases = [];
	for (let line in split(raw ?? '', '\n')) {
		let s = trim(line);
		if (!length(s))
			continue;
		let cols = split(s, /\s+/);
		if (length(cols) < 4)
			continue;
		let mac = valid_mac(cols[1]);
		let ip = clean_addr(cols[2]);
		if (!mac || (!is_ipv4(ip) && !is_ipv6(ip)))
			continue;
		let host = cols[3];
		if (host == '*' || host == '-')
			host = null;
		let expires = +cols[0];
		if (expires != expires)
			expires = 0;
		push(leases, {
			expires: expires,
			macaddr: mac,
			ipaddr: ip,
			hostname: host,
			clientid: cols[4] ?? null
		});
	}
	return leases;
}

function read_dhcp_leases() {
	let raw = fs.readfile(DHCP_LEASES_PATH);
	if (raw == null)
		return [];
	return parse_dhcp_leases(raw);
}

function read_static_hosts(cfg) {
	let hosts = {};
	if (!cfg)
		return hosts;
	try {
		cfg.foreach('dhcp', 'host', (s) => {
			let macs = type(s.mac) == 'array' ? s.mac : (type(s.mac) == 'string' ? split(trim(s.mac), /\s+/) : []);
			let ip = (type(s.ip) == 'string' && length(trim(s.ip))) ? clean_addr(s.ip) : null;
			let name = (type(s.name) == 'string' && length(trim(s.name))) ? trim(s.name) : null;
			for (let m in macs) {
				let mac = valid_mac(m);
				if (!mac)
					continue;
				let cur = hosts[mac] ?? { ip: null, name: null };
				if (ip && !cur.ip)
					cur.ip = ip;
				if (name && !cur.name)
					cur.name = name;
				hosts[mac] = cur;
			}
		});
	} catch (e) {}
	return hosts;
}

function read_ethers() {
	let out = [];
	for (let line in split(fs.readfile('/etc/ethers') ?? '', '\n')) {
		let s = trim(line);
		if (!length(s) || substr(s, 0, 1) == '#')
			continue;
		let cols = split(s, /\s+/);
		if (length(cols) < 2)
			continue;
		let mac = valid_mac(cols[0]);
		let ip = clean_addr(cols[1]);
		if (!mac) {
			mac = valid_mac(cols[1]);
			ip = clean_addr(cols[0]);
		}
		if (mac && (is_ipv4(ip) || is_ipv6(ip)))
			push(out, { mac, ip });
	}
	return out;
}

function parse_hosts_into(raw, names) {
	for (let line in split(raw ?? '', '\n')) {
		let s = trim(line);
		let hash = index(s, '#');
		if (hash >= 0)
			s = trim(substr(s, 0, hash));
		if (!length(s))
			continue;
		let cols = split(s, /\s+/);
		if (length(cols) < 2)
			continue;
		let ip = clean_addr(cols[0]);
		if (!is_ipv4(ip) && !is_ipv6(ip))
			continue;
		let key = ip_key(ip);
		if (!names[key])
			names[key] = cols[1];
	}
}

function read_host_names() {
	let names = {};
	parse_hosts_into(fs.readfile('/etc/hosts'), names);
	for (let p in (fs.glob('/tmp/hosts/*') ?? []))
		parse_hosts_into(fs.readfile(p), names);
	return names;
}

function read_self_macs() {
	let self = {};
	for (let p in (fs.glob('/sys/class/net/*/address') ?? [])) {
		let mac = valid_mac(fs.readfile(p));
		if (mac && mac != '00:00:00:00:00:00')
			self[mac] = true;
	}
	return self;
}

function ensure_entry(hints, mac) {
	let entry = hints[mac];
	if (!entry) {
		entry = { name: null, ipaddrs: [], ip6addrs: [] };
		hints[mac] = entry;
	}
	return entry;
}

function add_addr(entry, raw) {
	let addr = clean_addr(raw);
	if (is_ipv4(addr)) {
		for (let a in entry.ipaddrs)
			if (a == addr)
				return;
		push(entry.ipaddrs, addr);
	} else if (is_ipv6(addr)) {
		let key = canon_ip(addr);
		for (let a in entry.ip6addrs)
			if (canon_ip(a) == key)
				return;
		push(entry.ip6addrs, addr);
	}
}

function collect_host_hints(cfg) {
	let hints = {};
	let self_macs = read_self_macs();

	for (let lease in read_dhcp_leases()) {
		let mac = lease.macaddr;
		if (self_macs[mac])
			continue;
		let entry = ensure_entry(hints, mac);
		if (!entry.name && lease.hostname)
			entry.name = lease.hostname;
		add_addr(entry, lease.ipaddr);
	}

	let static_hosts = read_static_hosts(cfg);
	for (let mac, host in static_hosts) {
		if (self_macs[mac])
			continue;
		let entry = ensure_entry(hints, mac);
		if (!entry.name && host.name)
			entry.name = host.name;
		if (host.ip)
			add_addr(entry, host.ip);
	}

	let ethers = read_ethers();
	for (let item in ethers) {
		if (self_macs[item.mac])
			continue;
		let entry = ensure_entry(hints, item.mac);
		add_addr(entry, item.ip);
	}

	for (let line in split(run_command('ip neigh show 2>/dev/null'), '\n')) {
		let m = match(line, /^([0-9a-fA-F:.]+) dev ([A-Za-z0-9_.:-]+).*lladdr ([0-9a-fA-F:]{17})/);
		if (!m)
			continue;
		let mac = valid_mac(m[3]);
		if (!mac || self_macs[mac])
			continue;
		let entry = ensure_entry(hints, mac);
		add_addr(entry, m[1]);
	}

	let host_names = read_host_names();
	for (let mac, entry in hints) {
		if (entry.name)
			continue;
		for (let ip in entry.ipaddrs) {
			let n = host_names[ip_key(ip)];
			if (n) {
				entry.name = n;
				break;
			}
		}
		if (!entry.name) {
			for (let ip in entry.ip6addrs) {
				let n = host_names[ip_key(ip)];
				if (n) {
					entry.name = n;
					break;
				}
			}
		}
	}

	return hints;
}

export { parse_dhcp_leases, read_dhcp_leases, read_static_hosts, collect_host_hints };
