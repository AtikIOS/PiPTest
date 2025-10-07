//
//  ViewController.swift
//  Example
//
//  Created by Kofktu on 2022/01/03.
//

// MARK: -> Need Real Device <-
import UIKit
import AVKit
import AVFoundation

class ViewController: UIViewController {
    private var player: AVPlayer!
    private var playerLayer: AVPlayerLayer!
    private var pipController: AVPictureInPictureController?
    
    private let pipButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Toggle PiP", for: .normal)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupPlayer()
        setupUI()
        setupAudioSession()
        observeAppLifecycle()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupPlayer() {
        guard let url = URL(string: "https://www.w3schools.com/html/mov_bbb.mp4") else { return }
        player = AVPlayer(url: url)
        
        playerLayer = AVPlayerLayer(player: player)
        playerLayer.frame = CGRect(x: 20, y: 120, width: view.bounds.width - 40, height: 220)
        playerLayer.videoGravity = .resizeAspect
        view.layer.addSublayer(playerLayer)
        
        // PiP controller তৈরি
        if AVPictureInPictureController.isPictureInPictureSupported() {
            pipController = AVPictureInPictureController(playerLayer: playerLayer)
            pipController?.delegate = self
        }
        
        // auto play
        player.play()
    }
    
    private func setupUI() {
        view.addSubview(pipButton)
        NSLayoutConstraint.activate([
            pipButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pipButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16)
        ])
        pipButton.addTarget(self, action: #selector(pipButtonTapped), for: .touchUpInside)
    }
    
    @objc private func pipButtonTapped() {
        guard let pip = pipController else { return }
        if pip.isPictureInPictureActive {
            pip.stopPictureInPicture()
        } else if pip.isPictureInPicturePossible {
            pip.startPictureInPicture()
        } else {
            showAlert("PiP not possible")
        }
    }
    
    private func setupAudioSession() {
        // background audio/AV session activate করা ভালো যাতে অডিও প্লেব্যাক background-এও চলে।
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session error:", error)
        }
    }
    
    private func observeAppLifecycle() {
        // যখন অ্যাপ background/sceneWillResignActive হবে, তখন PiP শুরু করতে পারো।
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(appWillResignActive),
                                               name: UIApplication.willResignActiveNotification,
                                               object: nil)
    }
    
    @objc private func appWillResignActive() {
        guard let pip = pipController else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if !pip.isPictureInPictureActive && pip.isPictureInPicturePossible {
                pip.startPictureInPicture()
            }
        }
    }


    
    private func showAlert(_ msg: String) {
        let a = UIAlertController(title: nil, message: msg, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default))
        present(a, animated: true)
    }
}

// MARK: - AVPictureInPictureControllerDelegate
extension ViewController: AVPictureInPictureControllerDelegate {
    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print("PiP will start")
    }
    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print("PiP started")
    }
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        print("PiP failed:", error)
    }
    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print("PiP will stop")
    }
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        print("PiP stopped")
    }
}

