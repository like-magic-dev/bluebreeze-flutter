//
// Copyright (c) Like Magic e.U. and contributors. All rights reserved.
// Licensed under the MIT license. See LICENSE file in the project root for details.
//

import 'package:bluebreeze/bluebreeze.dart';
import 'package:bluebreeze_example/device.dart';
import 'package:flutter/material.dart';

class ScanWidget extends StatefulWidget {
  const ScanWidget({
    required this.manager,
    super.key,
  });

  final BBManager manager;

  @override
  State<ScanWidget> createState() => ScanWidgetState();
}

class ScanWidgetState extends State<ScanWidget> {
  final Map<String, BBScanResult> _scanResults = {};
  late final Future<bool> _supportsExtended = widget.manager.supportsExtended;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('BLE Scan'),
            FutureBuilder(
              future: _supportsExtended,
              builder: (builderContext, snapshot) => Text(
                switch (snapshot.data) {
                  true => 'Extended scan',
                  false => 'Legacy scan',
                  null => 'Waiting for Bluetooth',
                },
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          StreamBuilder(
            stream: widget.manager.scanEnabled.updates,
            builder: (builderContext, snapshot) {
              if (widget.manager.scanEnabled.value) {
                return TextButton(
                  onPressed: () => widget.manager.scanStop(),
                  child: const Text("STOP"),
                );
              } else {
                return TextButton(
                  onPressed: () => widget.manager.scanStart(),
                  child: const Text("START"),
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: widget.manager.scanResultsStream.map(
          (scanResult) {
            _scanResults[scanResult.device.id] = scanResult;
            return scanResult;
          },
        ),
        builder: (builderContext, snapshot) {
          final scanResults = _scanResults.values.toList();
          return ListView.builder(
            itemCount: scanResults.length,
            itemBuilder: (context, index) => ListTile(
              title: Text(
                scanResults[index].name ?? '-',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(scanResults[index].manufacturerName ?? '-'),
                  if (scanResults[index].advertisedServices.isNotEmpty)
                    Text(
                      scanResults[index].advertisedServices.join(', '),
                      style: const TextStyle(fontSize: 14),
                    ),
                ],
              ),
              trailing: Text(
                scanResults[index].rssi.toString(),
                style: const TextStyle(fontSize: 18),
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (builderContext) => DeviceWidget(
                    device: scanResults[index].device,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
