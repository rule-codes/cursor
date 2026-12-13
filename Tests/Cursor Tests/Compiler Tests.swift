#if os(macOS)
    import Compiler_Test_Support
    import Cursor
    import Foundation
    import Testing

    extension Cursor::Cursor {
        @Suite
        struct `Compiler emission enforces cursor output ownership` {
            struct Compilation {
                let status: Int32
                let diagnostic: String
                let emittedObject: Bool
            }

            struct Failure: Swift.Error {
                let underlying: any Swift.Error
            }
        }
    }

    extension Cursor::Cursor.`Compiler emission enforces cursor output ownership` {
        @Test
        func `Fresh owned values can be emitted before and after seeking`() throws {
            let compilation = try Self.emit(named: "Valid Owned Replay.swift")

            #expect(compilation.status == 0, Comment(rawValue: compilation.diagnostic))
            #expect(compilation.emittedObject)
        }

        @Test
        func `Borrowed values can be emitted again after their previous last use`() throws {
            let compilation = try Self.emit(named: "Valid Borrowed Replay.swift")

            #expect(compilation.status == 0, Comment(rawValue: compilation.diagnostic))
            #expect(compilation.emittedObject)
        }

        @Test
        func `A noncopyable output cannot be consumed twice`() throws {
            let diagnostic = try Self.rejection(named: "Double Consume Output.swift")

            #expect(diagnostic.contains("'value' consumed more than once"))
        }

        @Test
        func `A borrowed output cannot outlive its local backing storage`() throws {
            let diagnostic = try Self.rejection(named: "Escape Borrowed Output.swift")

            #expect(diagnostic.contains("lifetime-dependent value escapes its scope"))
        }

        @Test
        func `A cursor cannot seek while its borrowed output remains in use`() throws {
            let diagnostic = try Self.rejection(named: "Mutate Cursor With Live Output.swift")

            #expect(
                diagnostic.contains(
                    "overlapping accesses to 'cursor', but modification requires exclusive access"
                )
            )
        }

        @Test
        func `Backing storage cannot mutate while a borrowed output remains in use`() throws {
            let diagnostic = try Self.rejection(named: "Mutate Backing With Live Output.swift")

            #expect(
                diagnostic.contains(
                    "overlapping accesses to 'values', but modification requires exclusive access"
                )
            )
        }

        private static func rejection(named name: String) throws(Failure) -> String {
            let compilation = try emit(named: name)
            do {
                try #require(compilation.status != 0, "Fixture unexpectedly emitted successfully")
            } catch {
                throw Failure(underlying: error)
            }
            return compilation.diagnostic
        }

        private static func emit(named name: String) throws(Failure) -> Compilation {
            do {
                let manager = FileManager.default
                let products = try Compiler.Products(holding: "Cursor", above: Bundle.module)
                let fixtures = try #require(Bundle.module.resourceURL).appendingPathComponent("Fixtures")
                let fixture = fixtures.appendingPathComponent(name)
                try #require(manager.fileExists(atPath: fixture.path))
                let support = fixtures.appendingPathComponent("Support.swift")
                try #require(manager.fileExists(atPath: support.path))

                let directory = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                try manager.createDirectory(at: directory, withIntermediateDirectories: true)
                defer { try? manager.removeItem(at: directory) }
                let object = directory.appendingPathComponent("Proof.o")

                #if DEBUG
                    let optimization = "-Onone"
                #else
                    let optimization = "-O"
                #endif

                let run = try Compiler.run(
                    [
                        "-c", "-whole-module-optimization", "-parse-as-library", optimization,
                        "-swift-version", "6",
                        "-enable-experimental-feature", "Lifetimes",
                        "-module-name", "Proof",
                    ] + products.search + [support.path, fixture.path] + ["-o", object.path],
                    timeout: .seconds(30)
                )
                try #require(!run.signalled, Comment(rawValue: run.output))
                try #require(run.resolved, Comment(rawValue: run.output))
                return Compilation(
                    status: run.status,
                    diagnostic: run.output,
                    emittedObject: manager.fileExists(atPath: object.path)
                )
            } catch {
                throw Failure(underlying: error)
            }
        }
    }
#endif
