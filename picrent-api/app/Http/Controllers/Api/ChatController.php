<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ChatController extends Controller
{
    // GET /api/chat/messages
    public function index(Request $request)
    {
        $user = $request->user();

        $messages = DB::table('chat_messages')
            ->where('user_id', $user->id)
            ->orderBy('id')
            ->limit(500)
            ->get();

        // Pesan admin yang sudah dikirim dianggap telah dibaca saat customer membuka chat.
        DB::table('chat_messages')
            ->where('user_id', $user->id)
            ->where('sender', 'admin')
            ->whereNull('read_at')
            ->update(['read_at' => now(), 'updated_at' => now()]);

        return response()->json([
            'messages' => $messages,
        ]);
    }

    // POST /api/chat/messages
    public function store(Request $request)
    {
        $validated = $request->validate([
            'message' => ['required', 'string', 'max:5000'],
        ]);

        $user = $request->user();

        $id = DB::table('chat_messages')->insertGetId([
            'user_id' => $user->id,
            'sender' => 'customer',
            'message' => trim($validated['message']),
            'read_at' => null,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $message = DB::table('chat_messages')->where('id', $id)->first();

        return response()->json(['message' => $message], 201);
    }
}
